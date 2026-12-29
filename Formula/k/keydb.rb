class Keydb < Formula
  desc "Multithreaded fork of Redis"
  homepage "https://keydb.dev"
  url "https://github.com/Snapchat/KeyDB/archive/refs/tags/v6.3.4.tar.gz"
  sha256 "229190b251f921e05aff7b0d2f04b5676c198131e2abbec1e2cfb2e61215e2f3"
  license "BSD-3-Clause"
  revision 1

  bottle do
    rebuild 1
    manifest_sha256 "4dd38c2bd9f388229eeb435d6d38612ce292977c5c567d5a1f3cd163d5234254"
    sha256 cellar: :any, arm64_golden_gate: "f40eed28030c8d4e524828a254cb49e1ee3fd0dc40d130981b2eca7e98ffe29e"
    sha256 cellar: :any, arm64_tahoe:       "1cc57197a4807f7802367fb61805589216abd294a1d5b3d40829174229245382"
    sha256 cellar: :any, arm64_sequoia:     "7b190b44b0a66ce97ec07bcde6a81b28f3ff0062002fd0614a2d7595cbd07c23"
    sha256 cellar: :any, arm64_linux:       "d6c3e5f5f7caaff2ced1085b0efdb70d88c868b1a2c1ceb0436f6b1af27e5bb9"
    sha256 cellar: :any, x86_64_linux:      "376090894c7940a40257edb02bb1a2ba8776ddeabdcc3851e4edb8af4cb1be76"
  end

  # Last release on 2023-10-30 and last activity on 2024-04-04.
  # Also see: https://github.com/Snapchat/KeyDB/issues/895
  deprecate! date: "2026-10-04", because: :unmaintained
  disable! date: "2027-04-04", because: :unmaintained

  depends_on "pkgconf" => :build
  depends_on "openssl@4"

  uses_from_macos "curl"

  on_linux do
    depends_on "libuuid"
  end

  # Backport fixes for ARM Sonoma
  patch do
    url "https://github.com/Snapchat/KeyDB/commit/674d9fb7eea1e6cca6ac8da3b2d1a63dc38c9d2b.patch?full_index=1"
    sha256 "aa175e61c8a8b5c12f8608afdb20985a558c14cc94f69be43ab3e0e0c999a3bc"
    type :backport
    resolves "https://github.com/Snapchat/KeyDB/pull/737"
  end
  patch do
    url "https://github.com/Snapchat/KeyDB/commit/603ebb27fb82a27fb98b0feb6749b0f7661a1c4b.patch?full_index=1"
    sha256 "3cece0a51cc74606bcfa32f1b745b615078be5c67ba3e97287ce9c5c982c1ba7"
    type :backport
    resolves "https://github.com/Snapchat/KeyDB/pull/801"
  end

  # Allow building with OpenSSL 4
  patch :DATA

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    output = shell_output("#{bin}/keydb-server --test-memory 2")
    assert_match "Your memory passed this test", output
  end
end

__END__
diff --git a/src/tls.cpp b/src/tls.cpp
index 8a8a97a95..fefc84df0 100644
--- a/src/tls.cpp
+++ b/src/tls.cpp
@@ -578,7 +578,7 @@ bool tlsCheckCertificateAgainstAllowlist(tls_connection* conn, std::set<sdsstrin
     TCleanup certClen([cert]{X509_free(cert);});
 
     /* Check the common name (CN) of the certificate first */
-    X509_NAME_ENTRY * ne = X509_NAME_get_entry(X509_get_subject_name(cert), X509_NAME_get_index_by_NID(X509_get_subject_name(cert), NID_commonName, -1));
+    const X509_NAME_ENTRY * ne = X509_NAME_get_entry(X509_get_subject_name(cert), X509_NAME_get_index_by_NID(X509_get_subject_name(cert), NID_commonName, -1));
     *commonName = reinterpret_cast<const char*>(ASN1_STRING_get0_data(X509_NAME_ENTRY_get_data(ne)));
 
     tlsSetCertificateFingerprint(conn, cert);
