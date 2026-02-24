using {sap.capire.bookshop.CatalogService} from '../../srv/cat-service';

// ========================================================================
// ACTION (POPUP)
// ========================================================================
annotate CatalogService.submitOrder with(book @Common.Label: 'Select Book ID',
quantity                                      @Common.Label: 'Quantity to Order'
);

// ============================================================
// Bound Action: Order
// ============================================================

annotate CatalogService.Books with actions {
    order(quantity @Common.Label: 'Quantity to Order'
    );
};

// ============================================================
// 1. UI ENTITY REVIEWS
// ============================================================
annotate CatalogService.Reviews with @(
    UI.LineItem         : [
        {
            Label : 'Rating (1-5)',
            $Type : 'UI.DataFieldForAnnotation',
            Target: '@UI.DataPoint#Rating'
        },
        {
            Value: comment,
            Label: 'Comment'
        },
        {
            Value: r_date,
            Label: 'Date'
        },
        {
            Value: modifiedBy,
            Label: 'User'
        }
    ],
    UI.DataPoint #Rating: {
        Value        : rating,
        Visualization: #Rating,
        TargetValue  : 5
    }
);

// ============================================================
// BOOK REFERRER
// ============================================================
// intermidate
annotate CatalogService.BookReferrers with @(UI.LineItem: [
    {
        Value: referrer.name,
        Label: 'Referrer Name'
    },
    {
        Value: referrer.type,
        Label: 'Type'
    },
    {
        Value: quote,
        Label: 'Quote / Feedback'
    },
    {
        Value: referrer.website,
        Label: 'Website',
        $Type: 'UI.DataFieldWithUrl',
        Url  : referrer.website
    }
]);


// ========================================================================

//  UI ENTITY BOOKS

// ========================================================================
annotate CatalogService.Books with {
    ID       @title: 'Book ID';
    title    @title: 'Title';
    stock    @title: 'Stock';
    price    @title: 'Price';
    currency @title: 'Currency';
    author   @title                          : 'Author'
             @Common.Text                    : author.name
             @Common.TextArrangement         : #TextOnly
             @Common.ValueListWithFixedValues: true
             // --- NewMap ---
             @Common.SemanticObject          : 'Author'
             @Common.Action                  : 'display'
             @Common.SemanticObjectMapping   : [{
        LocalProperty         : author_ID,
        SemanticObjectProperty: 'ID'
    }];
};


annotate CatalogService.Books with @(
    UI.ListReport           : {initialLayout: #Expanded},
    // --- HEADER  ---
    UI.HeaderInfo           : {
        TypeName      : 'Book',
        TypeNamePlural: 'Books',
        Title         : {Value: title},
        Description   : {Value: author.name},
        ImageUrl      : 'https://raw.githubusercontent.com/SAP/openui5/master/src/sap.ui.core/test/sap/ui/core/images/SAPLogo.gif'

    },

    // --- KPIs HEADER ---
    UI.HeaderFacets         : [
        {
            $Type : 'UI.ReferenceFacet',
            Target: '@UI.DataPoint#Price',
            Label : 'Selling Price'
        },

        {
            $Type : 'UI.ReferenceFacet',
            Target: '@UI.DataPoint#Stock',
            Label : 'Stock Status'
        }

    ],

    UI.DataPoint #Price     : {
        Value: price,
        Title: 'Current Price'
    },


    UI.DataPoint #Stock     : {
        Value      : stock,
        Title      : 'Quantity',
        Criticality: criticality

    },

    // --- FILTER BAR ---
    UI.SelectionFields      : [
        title,
        author_ID,
        price
    ],


    // (TABLE COLUMNS & BUTTONS
    UI.LineItem             : [
        {
            Value: ID,
            Label: 'ID'
        },
        {
            Value: title,
            Label: 'Title'
        },

        {
            $Type : 'UI.DataFieldWithNavigationPath',
            Value : author_ID,
            Target: 'author',
            Label : 'Author'
        },

        {
            Value: stock,
            Label: 'Stock'
        },

        {
            Value      : stockMessage,
            Label      : 'Status',
            Criticality: criticality
        },

        {
            Value: price,
            Label: 'Price'
        },

        // 1. Nút Bound Action "Order" (Nằm trên từng dòng)
        {
            $Type : 'UI.DataFieldForAction',
            Action: 'sap.capire.bookshop.CatalogService.order',
            Label : 'Order',
            Inline: true
        },


        // 2. Nút Unbound Action "Submit Order" (Nằm trên Toolbar)

        {
            $Type             : 'UI.DataFieldForAction',
            Action            : 'sap.capire.bookshop.CatalogService.EntityContainer/submitOrder',
            Label             : 'Submit Order',
            InvocationGrouping: #Isolated
        }

    ],


    // --- TRANG CHI TIẾT (OBJECT PAGE HEADER BUTTONS) ---
    UI.Identification       : [{
        $Type : 'UI.DataFieldForAction',
        Action: 'sap.capire.bookshop.CatalogService.order',
        Label : 'Order This Book'
    }],

    // --- BODY ---
    UI.Facets               : [
        // 1. General Information (Giữ nguyên - cái này hiện Label ok vì nó là CollectionFacet)
        {
            $Type : 'UI.CollectionFacet',
            ID    : 'GeneralInfo',
            Label : 'General Information',
            Facets: [
                {
                    $Type : 'UI.ReferenceFacet',
                    Target: '@UI.FieldGroup#Main',
                    Label : 'Book Details'
                },
                {
                    $Type : 'UI.ReferenceFacet',
                    Target: '@UI.FieldGroup#Financial',
                    Label : 'Business Data'
                }
            ]
        },
        //Fix: warp inside CollectionFacet
        {
            $Type : 'UI.CollectionFacet',
            ID    : 'ReviewsSection',
            Label : 'Customer Reviews',
            Facets: [{
                $Type : 'UI.ReferenceFacet',
                Target: 'reviews/@UI.LineItem'
            }]
        },

        {
            $Type : 'UI.CollectionFacet',
            ID    : 'EndorsedSection',
            Label : 'Endorsed',
            Facets: [{
                $Type : 'UI.ReferenceFacet',
                Target: 'referrals/@UI.LineItem'
            }]
        }
    ],


    UI.FieldGroup #Main     : {Data: [
        {Value: title},
        {Value: author_ID},
    ]},


    UI.FieldGroup #Financial: {Data: [
        {Value: price},
        {Value: currency_code},
        {Value: stock},
        {
            Value: stockMessage,
            Label: 'Availability Note'
        }
    ]}
);
