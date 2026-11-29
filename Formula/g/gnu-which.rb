class GnuWhich < Formula
  desc "GNU implementation of which utility"
  # Previous homepage is dead. Have linked to the GNU Projects page for now.
  homepage "https://savannah.gnu.org/projects/which/"
  url "https://ftpmirror.gnu.org/which/which-2.26.tar.gz"
  mirror "https://ftp.gnu.org/gnu/which/which-2.26.tar.gz"
  sha256 "758dc7d6fb44b9a2812a2884cacc6d19227dd3258d165357381a752cfa94f4b2"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "2a3e3797dceda262d014ffb74d9c2c5d7759ccb64519f818be721665be80f647"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de82ad0140ea0b55e81ee61e81cb4d372cbf8da21b8eacbb728eee592d8f2e61"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "63ea2b93195dec34612ba6a5fb09788041a73f5e7058d9f2039baa141850ba8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e58b8e68927ecdacc3b7ba72472d6daf30599dad8d4ccb254d42014e8a8c767b"
    sha256 cellar: :any,                 arm64_linux:       "151fa67dc4737f259c6e371317332900278f00ca4fbb605a394900dfbfcf5cce"
    sha256 cellar: :any,                 x86_64_linux:      "13dc841ae19c501479b2daec9f0f44470db7b51c2b35b8701446aa6485446a94"
  end

  deny_network_access!

  def install
    ENV.append "CFLAGS", "-std=gnu17" if DevelopmentTools.clang_build_version >= 1700

    args = %W[
      --prefix=#{prefix}
      --disable-dependency-tracking
    ]

    args << "--program-prefix=g" if OS.mac?
    system "./configure", *args
    system "make", "install"

    if OS.mac?
      (libexec/"gnubin").install_symlink bin/"gwhich" => "which"
      (libexec/"gnuman/man1").install_symlink man1/"gwhich.1" => "which.1"
      (libexec/"gnubin").install_symlink "../gnuman" => "man"
    end
  end

  def caveats
    on_macos do
      <<~EOS
        GNU "which" has been installed as "gwhich".
        If you need to use it as "which", you can add a "gnubin" directory
        to your PATH from your bashrc like:

            PATH="#{opt_libexec}/gnubin:$PATH"
      EOS
    end
  end

  test do
    if OS.mac?
      system bin/"gwhich", "gcc"
      system opt_libexec/"gnubin/which", "gcc"
    else
      system bin/"which", "gcc"
    end
  end
end
