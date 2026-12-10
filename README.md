<p align="center">
  <img src="https://github.com/openpeeps/bag/blob/main/.github/logo.png" width="64px"><br>
  Validate HTTP input data in a fancy way.<br>👑 Written in Nim language
</p>

<p align="center">
  <code>nimble install bag</code>
</p>

<p align="center">
  <a href="https://openpeeps.github.io/bag">API reference</a><br>
  <img src="https://github.com/openpeeps/bag/workflows/test/badge.svg" alt="Github Actions"> | <img src="https://github.com/openpeep/bag/workflows/docs/badge.svg" alt="Github Actions">
</p>

## 😍 Key Features
- [x] Macro-based webform validation
- [x] Framework agnostic
- [x] i18n support
- [x] Based on [Valido package](https://github.com/openpeeps/valido)
- [x] Open Source | `MIT` License
- [x] Written in 👑 Nim language

## Examples

```nim
import bag

proc validateToken(path, input: string): bool =
  # your CSRF / token logic here
  result = input.len > 0

let data = @[
  ("email", "test@example.com"),
  ("password", "abc"),
  ("message", "Hello world")
]

let inputBag = newInputBag(inputTypeUrlEncoded)
inputBag.addRule(Rule(id: "email", ftype: tEmail,
  required: true, error: "auth.error.email"))
inputBag.addRule(Rule(id: "password", ftype: tPasswordStrength,
  required: true, error: "weak.password"))
inputBag.addRule(Rule(id: "message", ftype: tTextarea,
  required: true, error: "msg.empty",
  min: MinMax(length: 10, error: "msg.too.short"),
  max: MinMax(length: 500, error: "msg.too.long")))
inputBag.addRule(Rule(id: "remember", ftype: tCheckbox,
  required: false))
inputBag.addRule(Rule(id: "csrf", ftype: tNone,
  required: true, error: "csrf.invalid",
  callbackHandler: proc(input: string): bool =
    validateToken("/auth/login", input)))

inputBag.validate(data)

if inputBag.isInvalid:
  for (field, err) in inputBag.getErrors:
    echo field, ": ", err
```

### With `withBag` DSL

```nim
let data = @[
  ("email", "test@example.com"),
  ("password", "abc"),
  ("message", "Hello world")
]

withBag data:
  email: tEmail"auth.error.email"
  password: tPasswordStrength"weak.password"
  message: tTextarea"msg.empty":
    min: 10 or "msg.too.short"
    max: 500 or "msg.too.long"
  *remember: tCheckbox       # optional, default false
  csrf -> callback do(input: string) -> bool:
    result = validateToken("/auth/login", input)
do:
  if inputBag.isInvalid:
    for (field, err) in inputBag.getErrors:
      echo field, ": ", err
```

### Value ranges and patterns

```nim
withBag data:
  age: tNumber"bad.age":
    minVal: 18 or "too.young"
    maxVal: 99 or "too.old"
  zip: tRegexMatch"bad.zip":
    pattern: "^[0-9]{5}$"   # checked at compile time
do:
  if inputBag.isInvalid:
    for (field, err) in inputBag.getErrors:
      echo field, ": ", err
```

### Field types

HTML inputs: `tText`, `tTextarea`, `tPassword`, `tHidden`, `tSearch`, `tTel` (E.164 phone check), `tURL` (per-scheme check), `tEmail`, `tCheckbox`, `tRadio`, `tBool`, `tNumber`, `tRange`, `tSelect`, `tDate`, `tMonth`, `tTime`, `tWeek`, `tColor`, `tFile`, `tDatalist`.

String shapes: `tSlug`, `tUsername`, `tAscii`, `tNumeric`, `tBinary`, `tOctal`, `tScientific`, `tToken`, `tCSRF`, `tJWT`, `tSemVer`, `tMAC`, `tHostname`, `tSHA1`, `tSHA256`, `tSHA512`, `tRegexMatch`, plus `tAlpha`, `tAlphanumeric`, `tUppercase`, `tLowercase`, `tHex`, `tUUID`, `tBool`, `tFloat`, `tCard`, `tEAN`, `tIP`, `tJSON`, `tMD5`, `tPort`, `tDomain`, `tBase32`, `tBase58`, `tBase64`.

See the [full test suites](https://github.com/openpeeps/bag/blob/main/tests/test_validators.nim) for every supported field type.

### ❤ Contributions & Support
- 🐛 Found a bug? [Create a new Issue](https://github.com/openpeeps/bag/issues)
- 👋 Wanna help? [Fork it!](https://github.com/openpeeps/bag/fork)

### 🎩 License
Bag | MIT license. [Made by Humans from OpenPeeps](https://github.com/openpeeps).<br>
Copyright &copy; OpenPeeps & Contributors &mdash; All rights reserved.
