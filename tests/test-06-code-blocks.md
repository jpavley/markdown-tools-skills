# Code Block Edge Cases

## Table Inside Code Block

This table should NOT be formatted because it's in a code block:

```
| Raw | Table | Here |
|---|---|---|
| not | formatted | please |
```

## Pipes in Inline Code

The command `echo "hello | world"` uses a pipe character.

## Missing Language Tag

```
function hello() {
    console.log("hi");
}
```

## Proper Code Block

```javascript
function goodbye() {
    console.log("bye");
}
```

## Table After Code Block

| Col A | Col B |
| --- | --- |
| After | Code |
