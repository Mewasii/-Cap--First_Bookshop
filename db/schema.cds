using {
  Currency,
  managed,
  sap
} from '@sap/cds/common';

namespace sap.capire.bookshop.entities;

entity Books : managed {
  key ID       : Integer;
      title    : localized String(111);
      descr    : localized String(1111);
      author   : Association to Authors;
      genre    : Association to Genres;
      stock    : Integer;
      price    : Decimal(9, 2);
      currency : Currency;
      referrals : Composition of many BookReferrers on referrals.book = $self;
      reviews  : Composition of many Reviews
                   on reviews.book = $self;
}

entity Reviews : managed {
  key ID      : Integer;
      book    : Association to Books;
      rating  : Integer @assert.range: [
        1,
        5
      ];
      comment : String(1000);
      r_date  : Date;
}

entity BookReferrers : managed {
  key ID    : UUID;
  book      : Association to Books;
  referrer  : Association to Referrers; 
  quote     : String(500);              
}

entity Referrers : managed {
  key ID   : Integer;
  name     : String(200);
  type     : String(50);
  website  : String(255);
}


entity Authors : managed {
  key ID    : Integer;
      name  : String(111);
      books : Association to many Books
                on books.author = $self;
}

entity Genres : sap.common.CodeList {
  key ID       : Integer;
      parent   : Association to Genres;
      children : Composition of many Genres
                   on children.parent = $self;
}

entity Products {
  key ID    : Integer;
      title : String;
      stock : Integer;
}

entity Orders {
  key ID    : Integer;
      Items : Composition of many OrderItems;
}

aspect OrderItems {
  key pos      : Integer;
      product  : Association to Products;
      quantity : Integer;
}
