class Newlisp < Formula
  desc "Lisp-like, general-purpose scripting language"
  homepage "https://www.newlisp.org/"
  # url "https://www.newlisp.org/downloads/newlisp-10.7.5.tgz"
  url "https://deb.debian.org/debian/pool/main/n/newlisp/newlisp_10.7.5.orig.tar.gz"
  sha256 "dc2d0ff651c2b275bc4af3af8ba59851a6fb6e1eaddc20ae75fb60b1e90126ec"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "b047b4ddd20f1a2caa67750d5189bfc07f219aef42c94d5986d6fbf5324ebe9a"
    sha256 arm64_golden_gate: "38cfdf51233f82d62778d182abe4f7b606bb3a4bb99221893fa5ade61bc3112d"
    sha256 arm64_tahoe:       "cd0b1afe583ffbacd299097ba50acf21f8343d26301612afad78ce5ce18f56a6"
    sha256 arm64_sequoia:     "c650062494ac00fe19dc828930d6748e11cb89b40b8f9bb248425b7a8dec8cc7"
    sha256 arm64_sonoma:      "0e8d339d431c08f09ddf67a8dd660d483fd3938c0a59f8d7d829e1ead255014d"
    sha256 arm64_ventura:     "d09695295bc9ea5c143ab9dfb53757b6e932e71139247b3083df2fb47361d76f"
    sha256 arm64_monterey:    "1fb90e4713da55257988e767547c82613586e3a441e007a629e878644955cc89"
    sha256 arm64_big_sur:     "24b3c02002fa7c832d9a817c552b19bd520ae06f82ab526b8e993ae0a3d77d99"
    sha256 sonoma:            "c93f69c7ac6f198414614637a6096a33fe9141eff9c163f5fb3db50f297fd441"
    sha256 ventura:           "bd14b986d863616e21e87c3be80588f2e085c7e0ba6dde2021a86b3d362df0e0"
    sha256 monterey:          "e7e6ab4d066923848b35a24c5a85cb357be0ab15d76fc9dbe5c87e2625c18b1a"
    sha256 big_sur:           "509f6892a0eabf53cebe424f2f2163ded090b7942e8fe8e43047f43781b0535e"
    sha256 arm64_linux:       "edfae18568fbac79130190be9410e674c4955be13f666e19b5dd5a1782633ea8"
    sha256 x86_64_linux:      "27f5be3e4e9319afe264a0394127ddbfdaf6d4f8da25b790af9b25d559c23c13"
  end

  # Homepage and source URL are inaccessible
  deprecate! date: "2026-10-22", because: :repo_removed
  disable! date: "2027-10-22", because: :repo_removed

  depends_on "readline"

  # `make check` runs a server that needs to bind to port
  allow_network_access! :build

  def install
    # Required to use our configuration
    ENV.append_to_cflags "-DNEWCONFIG -c"

    system "./configure-alt", "--prefix=#{prefix}", "--mandir=#{man}"
    system "make"
    system "make", "check"
    system "make", "install"
  end

  def caveats
    <<~EOS
      If you have brew in a custom prefix, the included examples
      will need to be be pointed to your newlisp executable.
    EOS
  end

  test do
    path = testpath/"test.lsp"
    path.write <<~LISP
      (println "hello")
      (exit 0)
    LISP

    assert_equal "hello\n", shell_output("#{bin}/newlisp #{path}")
  end
end
