# Elements RTL (a.k.a. RTL2)

<img src="https://docs.elementscompiler.com/API/ElementsRTL/ElementsRTL-256.png" width="128" style="float: right;" />
Elements RTL is an open source library for Elements that aims to create a common set of classes that can be used on all supported target platforms – .NET, Cocoa and Java – in order to enable more code sharing between these platforms. It is available for all four languages and on all four platforms.

Use of the Elements RTL library in your projects is entirely *optional*. By default/design, Elements projects start out working directly against the native APIs of each platform. It is your decision whether to add a reference to Elements RTL and to start using its APIs as well – usually if your intention is to create code that can be shared across platforms.

## P-256 keys on Cooper

The Cooper Elements JAR includes `RemObjects.Elements.RTL.P256Key`. Use
`Generate()` for a fresh key or pass a JCA key pair and an agreement provider
name (empty for the default). `PublicPoint()` returns a copy of the 65-byte
uncompressed point. `Sign` and `Verify` operate on message bytes with SHA-256
and DER-encoded ECDSA. Pass the result of `Agree` to your protocol's KDF.

For Android, reference the JAR and import
`Source/RemObjects.Elements.RTL/Elements.RTL.Android.projitems` in one
Android project unless a dependency already includes this adapter.
`AndroidKeyStore.OpenP256(alias, false)` opens or creates a signing key on API 23+.
Pass `true` from first use if you also need [key agreement](https://developer.android.com/reference/android/security/keystore/KeyProperties#PURPOSE_AGREE_KEY)
(API 31+). Call off the UI thread. An incompatible alias raises an exception.
Choose a new alias and explicitly re-establish trust when rotating keys.

## See Also

* [Elements Homepage](http://www.elementscompiler.com/)
* [Elements RTL Homepage](https://www.elementscompiler.com/elements/rtl)
* [Elements RTL API Reference](https://docs.elementscompiler.com/API/ElementsRTL/) on docs.elementscompiler.com
