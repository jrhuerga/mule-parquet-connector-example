# mule-parquet-connector-example
Demo application showcasing the Mule Parquet Connector capabilities

The scheduler generates 5,000 employees in memory with the DataWeave Mock Data Generators Library,
converts the JSON dataset to Avro, writes and reads it through the file and stream operations, and
logs PASS/FAIL reports for the shape of the returned records, record count, vacation days and average
tenure. It also creates a small employee dataset, writes it as a Parquet stream and validates the
returned Avro schema, including nested vacation fields and date logical types.
The generated dataset is kept only in Mule variables and the temporary file operation artifact is
deleted after validation.
