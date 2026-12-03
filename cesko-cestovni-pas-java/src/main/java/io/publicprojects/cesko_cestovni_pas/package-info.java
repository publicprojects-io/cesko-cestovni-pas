/**
 * Validate the Czech Passport Number of Czech Republic (Cestovní pas).
 *
 * <p>Usually an eight-digit number (sometimes longer) printed on the data page of the biometric Czech
 * passport issued by the Ministry of the Interior.
 *
 * <p>Eight digits, or nine for some newer documents. No check digit is published, so only the
 * characters and the length are checked.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code cesko-cestovni-pas}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.cesko_cestovni_pas;
