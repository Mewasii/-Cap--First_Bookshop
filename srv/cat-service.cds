namespace sap.capire.bookshop;

using {sap.capire.bookshop.entities as my} from '../db/schema';
@path: 'catalog'
service CatalogService {

  @odata.draft.enabled
  entity Books         as
    select from my.Books {
      *,

      virtual null as stockMessage : String,

      virtual null as criticality  : Integer

    }
    actions {
      action order(quantity: Integer) returns Integer;
    };

  action submitOrder(book: Books:ID, quantity: Integer) returns Integer;
  entity Author        as projection on my.Authors;
  entity Genres        as projection on my.Genres;

  @readonly
  entity Referrers     as projection on my.Referrers;

  entity BookReferrers as projection on my.BookReferrers;
}
