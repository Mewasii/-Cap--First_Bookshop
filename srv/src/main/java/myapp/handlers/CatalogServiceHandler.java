package myapp.handlers;

import java.math.BigDecimal;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.sap.cds.ql.Select;
import com.sap.cds.ql.Update;
import com.sap.cds.services.ErrorStatuses;
import com.sap.cds.services.ServiceException;
import com.sap.cds.services.cds.CqnService;
import com.sap.cds.services.draft.DraftService;
import com.sap.cds.services.handler.EventHandler;
import com.sap.cds.services.handler.annotations.After;
import com.sap.cds.services.handler.annotations.Before;
import com.sap.cds.services.handler.annotations.On;
import com.sap.cds.services.handler.annotations.ServiceName;
import com.sap.cds.services.persistence.PersistenceService;

import cds.gen.sap.capire.bookshop.catalogservice.Books;
import cds.gen.sap.capire.bookshop.catalogservice.BooksOrderContext;
import cds.gen.sap.capire.bookshop.catalogservice.Books_;
import cds.gen.sap.capire.bookshop.catalogservice.CatalogService_;
import cds.gen.sap.capire.bookshop.catalogservice.SubmitOrderContext;


@Component
@ServiceName(CatalogService_.CDS_NAME)
public class CatalogServiceHandler implements EventHandler {

    @Autowired
    PersistenceService db;
    @Autowired
    DraftService draftService;

   @After(event = CqnService.EVENT_READ, entity = Books_.CDS_NAME)
    public void processBooks(List<Books> books) {
        for (Books book : books) {
            String title = book.getTitle();
            Integer stock = book.getStock();
            if (title != null && stock != null && stock > 20) {
                if (!title.contains("-- 11% discount!")) {
                    book.setTitle(title + " -- 11% discount!");
                }
            }
            if (stock == null) {
                book.setStockMessage("Unstocked");
                book.setCriticality(0); 
            } else if (stock <= 0) {
                book.setStockMessage("Out of Stock");
                book.setCriticality(1); 
            } else if (stock < 20) {
                book.setStockMessage("Running out (" + stock + " Left)");
                book.setCriticality(2); 
            } else {
                book.setStockMessage("Ready");
                book.setCriticality(3); 
            }
        }
    }

    private void commonValidation(Books book) {
        if (book.getStock() != null && book.getStock() < 0) {
            throw new ServiceException(ErrorStatuses.BAD_REQUEST, "Stock cannot be negative");
        }
        if (book.getPrice() != null && book.getPrice().compareTo(BigDecimal.ZERO) < 0) {
            throw new ServiceException(ErrorStatuses.BAD_REQUEST, "Price must be >= 0");
        }
    }

    @Before(event = DraftService.EVENT_DRAFT_PATCH, entity = Books_.CDS_NAME)
    public void beforePatchDraft(Books book) {
        commonValidation(book);
    }

    // @Before(event = DraftService.EVENT_DRAFT_SAVE, entity = Books_.CDS_NAME)
    // public void beforeActivateDraft(Books book) {
    //     commonValidation(book);
    // }

    @After(event = CqnService.EVENT_CREATE, entity = Books_.CDS_NAME)
    public void afterCreate(Books book) {
        commonValidation(book);
        book.setTitle(book.getTitle() + " (NEW)");
    }

    // --- 4. ACTIONS ---

    //unbound
    @On(event = SubmitOrderContext.CDS_NAME)
    public void onSubmitOrder(SubmitOrderContext context) {
        Integer bookId = context.getBook();
        Integer quantity = context.getQuantity();

        if (bookId == null || quantity == null || quantity <= 0) {
            throw new ServiceException(ErrorStatuses.BAD_REQUEST, "Invalid book ID or quantity");
        }

        // Truy vấn thực thể Active (IsActiveEntity=true mặc định trong PersistenceService) 
        Books book = db.run(Select.from(Books_.class).where(b -> b.ID().eq(bookId)))
                .first(Books.class)
                .orElseThrow(() -> new ServiceException(ErrorStatuses.NOT_FOUND, "Book not found"));

        if (book.getStock() < quantity) {
            throw new ServiceException(ErrorStatuses.BAD_REQUEST, "Not enough stock. Available: " + book.getStock());
        }

        int newStock = book.getStock() - quantity;
        db.run(Update.entity(Books_.class)
                .data(Books.STOCK, newStock)
                .where(b -> b.ID().eq(bookId)));

        context.setResult(newStock);
        context.setCompleted();
    }
   //bound
    @On(event = BooksOrderContext.CDS_NAME) 
    public void onOrder(BooksOrderContext context) {
        
        Integer quantity = context.getQuantity();
        if (quantity == null || quantity <= 0) {
            throw new ServiceException(ErrorStatuses.BAD_REQUEST, "Quantity must be > 0");
        }

        Books book = db.run(context.getCqn())
                       .single(Books.class);
        int currentStock = (book.getStock() == null) ? 0 : book.getStock();
        if (currentStock < quantity) {
            throw new ServiceException(ErrorStatuses.BAD_REQUEST, 
                "Not enough stock. Available: " + currentStock);
        }

        int newStock = currentStock - quantity;
        db.run(Update.entity(Books_.class)
                .data(Books.STOCK, newStock)
                .where(b -> b.ID().eq(book.getId())));
        context.setResult(newStock);
        context.setCompleted();
    }
}
