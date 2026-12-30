/// The doctor's fee as text. A fee of 0 means the doctor chose not to set one.
String feeText(Object? price) => price is int && price > 0 ? '$price شيكل' : 'غير محدد';
