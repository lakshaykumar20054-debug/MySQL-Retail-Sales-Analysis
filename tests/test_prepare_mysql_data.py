import unittest
import pandas as pd
from prepare_mysql_data import prepare_frame, SOURCE_COLUMNS


class PrepareFrameTests(unittest.TestCase):
    def test_columns_types_and_whitespace(self):
        source = pd.DataFrame([{
            "InvoiceNo": 12345, "StockCode": "A1", "Description": "Sample item",
            "Quantity": 2, "InvoiceDate": "2010-12-01 08:26:00",
            "UnitPrice": 2.555, "CustomerID": 17850.0, "Country": " United Kingdom "
        }])
        result = prepare_frame(source)
        self.assertEqual(list(result.columns), SOURCE_COLUMNS)
        self.assertEqual(result.loc[0, "InvoiceNo"], "12345")
        self.assertEqual(result.loc[0, "CustomerID"], "17850")
        self.assertEqual(result.loc[0, "Country"], "United Kingdom")
        self.assertEqual(result.loc[0, "InvoiceDate"], "2010-12-01 08:26:00")

    def test_missing_customer_remains_null(self):
        source = pd.DataFrame([{
            "InvoiceNo": "536365", "StockCode": "A1", "Description": "Item",
            "Quantity": 1, "InvoiceDate": "2010-12-01 08:26:00",
            "UnitPrice": 1.0, "CustomerID": None, "Country": "France"
        }])
        result = prepare_frame(source)
        self.assertTrue(pd.isna(result.loc[0, "CustomerID"]))


if __name__ == "__main__":
    unittest.main()
