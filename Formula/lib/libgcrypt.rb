class Libgcrypt < Formula
  desc "Cryptographic library based on the code from GnuPG"
  homepage "https://gnupg.org/related_software/libgcrypt/"
  url "https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.5.tar.bz2"
  sha256 "e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd"
  license all_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later"]
  compatibility_version 1

  livecheck do
    url "https://gnupg.org/ftp/gcrypt/libgcrypt/"
    regex(/href=.*?libgcrypt[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "e92ad33407ae83516a945fa22f7b0f331230e7241b080ba6be056b1dda0880d6"
    sha256 cellar: :any, arm64_golden_gate: "902143a4847c9e1b24fdfee18ca50b9b6a241eeeafeff04ce843b4fe2d2c3e00"
    sha256 cellar: :any, arm64_tahoe:       "439c1b2d3e13be48b89cf3bc50237062c969f57265a0089cb91164fc9b12f7be"
    sha256 cellar: :any, arm64_sequoia:     "452b70db44ac1f61bd517b583229a67d63c7c594ce272be6f728734a5d964ed4"
    sha256 cellar: :any, arm64_linux:       "34cdd8aa6c33f6619c1673a70cd3d01b8629f2b7ef4ff3e7df282c806069fed0"
    sha256 cellar: :any, x86_64_linux:      "2c9fe47503c3f0e2833cbf5f33ab93fb051098360e1da6cf9902ca40f9084937"
  end

  depends_on "libgpg-error"

  deny_network_access!

  def install
    system "./configure", "--disable-asm",
                          "--disable-silent-rules",
                          "--enable-static",
                          "--with-libgpg-error-prefix=#{formula_opt_prefix("libgpg-error")}",
                          *std_configure_args

    # The jitter entropy collector must be built without optimisations
    ENV.O0 { system "make", "-C", "random", "rndjent.o", "rndjent.lo" }

    # Parallel builds work, but only when run as separate steps
    system "make"
    system "make", "check"
    system "make", "install"

    # avoid triggering mandatory rebuilds of software that hard-codes this path
    inreplace bin/"libgcrypt-config", prefix, opt_prefix
  end

  test do
    touch "testing"
    output = shell_output("#{bin}/hmac256 \"testing\" testing")
    assert_match "0e824ce7c056c82ba63cc40cffa60d3195b5bb5feccc999a47724cc19211aef6", output
  end
end
