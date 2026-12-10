import std/unittest
import bag

suite "Slug and username":
  test "tSlug - valid passes":
    let data = [("slug", "hello-world-123")]
    withBag data:
      slug: tSlug"slug.invalid"
    do:
      check inputBag.isValid

  test "tSlug - invalid fails":
    let data = [("slug", "Hello_World")]
    withBag data:
      slug: tSlug"slug.invalid"
    do:
      check inputBag.isInvalid

  test "tUsername - valid passes":
    let data = [("user", "john_doe.99")]
    withBag data:
      user: tUsername"user.invalid"
    do:
      check inputBag.isValid

  test "tUsername - invalid fails":
    let data = [("user", "ab")]
    withBag data:
      user: tUsername"user.invalid"
    do:
      check inputBag.isInvalid

suite "Tokens and JWT":
  test "tToken - valid passes":
    let data = [("tok", "aB3_-xYz12345678")]
    withBag data:
      tok: tToken"tok.invalid"
    do:
      check inputBag.isValid

  test "tToken - too short fails":
    let data = [("tok", "short")]
    withBag data:
      tok: tToken"tok.invalid"
    do:
      check inputBag.isInvalid

  test "tCSRF - token charset enforced":
    let valid = [("csrf", "some-token-value-123")]
    withBag valid:
      csrf: tCSRF"csrf.invalid":
        min: 5 or "csrf.short"
    do:
      check inputBag.isValid
    let invalid = [("csrf", "has space!!")]
    withBag invalid:
      csrf: tCSRF"csrf.invalid":
        min: 5 or "csrf.short"
    do:
      check inputBag.isInvalid

  test "tJWT - valid passes":
    let data = [("jwt", "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0In0.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c")]
    withBag data:
      jwt: tJWT"jwt.invalid"
    do:
      check inputBag.isValid

  test "tJWT - invalid fails":
    let data = [("jwt", "not-a-jwt")]
    withBag data:
      jwt: tJWT"jwt.invalid"
    do:
      check inputBag.isInvalid

suite "SemVer, MAC, hostname":
  test "tSemVer - valid passes":
    let data = [("ver", "2.1.0-rc.1")]
    withBag data:
      ver: tSemVer"ver.invalid"
    do:
      check inputBag.isValid

  test "tSemVer - invalid fails":
    let data = [("ver", "1.2")]
    withBag data:
      ver: tSemVer"ver.invalid"
    do:
      check inputBag.isInvalid

  test "tMAC - valid passes":
    let data = [("mac", "AA:BB:CC:DD:EE:FF")]
    withBag data:
      mac: tMAC"mac.invalid"
    do:
      check inputBag.isValid

  test "tMAC - invalid fails":
    let data = [("mac", "not-a-mac")]
    withBag data:
      mac: tMAC"mac.invalid"
    do:
      check inputBag.isInvalid

  test "tHostname - valid passes":
    let data = [("host", "my-host-1.example.com")]
    withBag data:
      host: tHostname"host.invalid"
    do:
      check inputBag.isValid

  test "tHostname - invalid fails":
    let data = [("host", "bad_host.example.com")]
    withBag data:
      host: tHostname"host.invalid"
    do:
      check inputBag.isInvalid

suite "Numeric strings":
  test "tNumeric - valid passes":
    let data = [("n", "-42.5")]
    withBag data:
      n: tNumeric"num.invalid"
    do:
      check inputBag.isValid

  test "tNumeric - exponent fails":
    let data = [("n", "1e10")]
    withBag data:
      n: tNumeric"num.invalid"
    do:
      check inputBag.isInvalid

  test "tBinary / tOctal":
    let b = [("b", "0b1010")]
    withBag b:
      b: tBinary"bin.invalid"
    do:
      check inputBag.isValid
    let bBad = [("b", "102")]
    withBag bBad:
      b: tBinary"bin.invalid"
    do:
      check inputBag.isInvalid
    let o = [("o", "0o755")]
    withBag o:
      o: tOctal"oct.invalid"
    do:
      check inputBag.isValid
    let oBad = [("o", "8")]
    withBag oBad:
      o: tOctal"oct.invalid"
    do:
      check inputBag.isInvalid

  test "tScientific":
    let valid = [("s", "1.5E-3")]
    withBag valid:
      s: tScientific"sci.invalid"
    do:
      check inputBag.isValid
    let invalid = [("s", "42")]
    withBag invalid:
      s: tScientific"sci.invalid"
    do:
      check inputBag.isInvalid

  test "tNumber with minVal/maxVal":
    let ok = [("age", "42")]
    withBag ok:
      age: tNumber"bad.age":
        minVal: 18 or "too.young"
        maxVal: 99 or "too.old"
    do:
      check inputBag.isValid
    let young = [("age", "12")]
    withBag young:
      age: tNumber"bad.age":
        minVal: 18 or "too.young"
        maxVal: 99 or "too.old"
    do:
      check inputBag.isInvalid
      check inputBag.getErrors[0][1] == "too.young"
    let old = [("age", "100")]
    withBag old:
      age: tNumber"bad.age":
        minVal: 18 or "too.young"
        maxVal: 99 or "too.old"
    do:
      check inputBag.isInvalid
      check inputBag.getErrors[0][1] == "too.old"

suite "Hashes and ascii":
  test "tSHA256 - valid passes":
    let data = [("h", "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")]
    withBag data:
      h: tSHA256"hash.invalid"
    do:
      check inputBag.isValid

  test "tSHA256 - invalid fails":
    let data = [("h", "xyz")]
    withBag data:
      h: tSHA256"hash.invalid"
    do:
      check inputBag.isInvalid

  test "tSHA1 / tSHA512":
    let s1 = [("h", "da39a3ee5e6b4b0d3255bfef95601890afd80709")]
    withBag s1:
      h: tSHA1"hash.invalid"
    do:
      check inputBag.isValid
    let s512 = [("h", "cf83e1357eefb8bdf1542850d66d8007d620e4050b5715dc83f4a921d36ce9ce47d0d13c5d85f2b0ff8318d2877eec2f63b931bd47417a81a538327af927da3e")]
    withBag s512:
      h: tSHA512"hash.invalid"
    do:
      check inputBag.isValid

  test "tAscii":
    let valid = [("s", "hello!")]
    withBag valid:
      s: tAscii"ascii.invalid"
    do:
      check inputBag.isValid
    let invalid = [("s", "münchen")]
    withBag invalid:
      s: tAscii"ascii.invalid"
    do:
      check inputBag.isInvalid

suite "Regex match":
  test "tRegexMatch - matching passes":
    let data = [("zip", "12345")]
    withBag data:
      zip: tRegexMatch"bad.zip":
        pattern: "^[0-9]{5}$"
    do:
      check inputBag.isValid

  test "tRegexMatch - mismatch fails":
    let data = [("zip", "abcde")]
    withBag data:
      zip: tRegexMatch"bad.zip":
        pattern: "^[0-9]{5}$"
    do:
      check inputBag.isInvalid
      check inputBag.getErrors[0][1] == "bad.zip"

  test "tRegexMatch via plain calls":
    let bag = newInputBag(inputTypeUrlEncoded)
    bag.addRule(Rule(id: "zip", ftype: tRegexMatch, required: true,
      error: "bad.zip", regexPattern: "^[0-9]{5}$"))
    bag.validate([("zip", "12345")])
    check bag.isValid

suite "Strengthened fields":
  test "tTel validates phone numbers":
    let valid = [("phone", "+1 (201) 555-0123")]
    withBag valid:
      phone: tTel"phone.invalid"
    do:
      check inputBag.isValid
    let invalid = [("phone", "not-a-phone")]
    withBag invalid:
      phone: tTel"phone.invalid"
    do:
      check inputBag.isInvalid

  test "tURL accepts any known scheme":
    let web = [("url", "https://example.com/path?q=1")]
    withBag web:
      url: tURL"url.invalid"
    do:
      check inputBag.isValid
    let ftp = [("url", "ftp://user@example.com/file.txt")]
    withBag ftp:
      url: tURL"url.invalid"
    do:
      check inputBag.isValid
    let bad = [("url", "not-a-url")]
    withBag bad:
      url: tURL"url.invalid"
    do:
      check inputBag.isInvalid

  test "tBool accepts checkbox values":
    for val in ["1", "true", "on", "checked", "0", "false", "off", "unchecked"]:
      let data = [( "flag", val)]
      withBag data:
        flag: tBool"bool.invalid"
      do:
        check inputBag.isValid
    let bad = [("flag", "yes")]
    withBag bad:
      flag: tBool"bool.invalid"
    do:
      check inputBag.isInvalid
