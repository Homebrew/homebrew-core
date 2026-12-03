class LibgpgError < Formula
  desc "Common error values for all GnuPG components"
  homepage "https://www.gnupg.org/related_software/libgpg-error/"
  url "https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-1.62.tar.bz2"
  sha256 "d83366a8b18ed79fcd8225bf5711bf7091edde40728b6a490b8ad0a7c012efd7"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url "https://gnupg.org/ftp/gcrypt/libgpg-error/"
    regex(/href=.*?libgpg-error[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "72c7d6f686d6dce8de2e84450b1220d968ec476b4bb7c70148ed223e5dfec5ea"
    sha256 arm64_golden_gate: "aa117eaa83e53074a6aa1b8eaf6af4b53712dfe20d24996da2ceafa3525e78a9"
    sha256 arm64_tahoe:       "c0f626f568ee8fc597dc6878fb5c282b919f6141303f9ef5b8f7789119fd02e5"
    sha256 arm64_sequoia:     "dc88aad34dac8736ba30a0b223f331b2f4e4ab362a2face97a3e6bcbc48f9312"
    sha256 arm64_linux:       "3e95a51ea16be3e6bc8e92a723a860b035c6d9c555a7cbf5c6a2eb88b73cfbc7"
    sha256 x86_64_linux:      "fd50d1424b3e747e413a548dc61033aabe4a51c13b03df9a047bf1ac8c4956a8"
  end

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    # NOTE: gpg-error-config is deprecated upstream, so we should remove this at some point.
    # https://dev.gnupg.org/T5683
    system "./configure", *std_configure_args,
                          "--disable-silent-rules",
                          "--enable-install-gpg-error-config",
                          "--enable-static"
    system "make", "install"

    # avoid triggering mandatory rebuilds of software that hard-codes this path
    inreplace [bin/"gpg-error-config", lib/"pkgconfig/gpg-error.pc"], prefix, opt_prefix
  end

  test do
    system bin/"gpgrt-config", "--libs"
  end
end
