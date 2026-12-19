class Zsh < Formula
  desc "UNIX shell (command interpreter)"
  homepage "https://www.zsh.org/"
  license all_of: [
    "MIT-Modern-Variant",
    "GPL-2.0-only", # Completion/Linux/Command/_qdbus, Completion/openSUSE/Command/{_osc,_zypper}
    "GPL-2.0-or-later", # Completion/Unix/Command/_darcs
    "ISC", # Src/openssh_bsd_setres_id.c
  ]
  compatibility_version 1

  stable do
    url "https://downloads.sourceforge.net/project/zsh/zsh/5.9.3/zsh-5.9.3.tar.xz"
    mirror "https://www.zsh.org/pub/zsh-5.9.3.tar.xz"
    sha256 "460a07591097aab196da8befad6941e9495bd8412d1470e2fc3fac6b74d40c26"

    resource "htmldoc" do
      url "https://downloads.sourceforge.net/project/zsh/zsh-doc/5.9.3/zsh-5.9.3-doc.tar.xz"
      mirror "https://www.zsh.org/pub/zsh-5.9.3-doc.tar.xz"
      sha256 "c1e5846ff4b6d18eb3f1f9839eaa58c34721aedc382bf2c9dad8a81448d65c11"

      livecheck do
        formula :parent
      end
    end
  end

  livecheck do
    url "https://sourceforge.net/projects/zsh/rss?path=/zsh"
  end

  bottle do
    manifest_sha256 "3a1b9e5de19fa1cb38ea7927f3acb3eb8c423b93f14ed518dc8a93d0d232a36e"
    sha256 arm64_golden_gate: "bbe3df22031ef5be200047686c352d7b2751c3dbd60541165a51e14047b395ee"
    sha256 arm64_tahoe:       "f0289badd59daa263e0db9d2c1e6a984e9040093bb20292ef344f38b6f3b974d"
    sha256 arm64_sequoia:     "7ce9409d4c4c04743e3545f3cd69bee287b636672c425fb5bb0d0bc97a336d4d"
    sha256 arm64_linux:       "c8d7e3f9cfa8805298e20ff2e57b312c08fcadf885280f6f3ab666d5e283c6fb"
    sha256 x86_64_linux:      "c25416ebe7de1a9969b93a6e7b6e6819ce43a305f5f303514cd44c75cc5472b1"
  end

  head do
    url "https://git.code.sf.net/p/zsh/code.git", branch: "master"
    depends_on "autoconf" => :build
  end

  depends_on "ncurses"
  depends_on "pcre2"

  on_system :linux, macos: :ventura_or_newer do
    depends_on "texinfo" => :build
  end

  deny_network_access!

  def install
    system "Util/preconfig" if build.head?

    args = %W[
      --enable-fndir=#{pkgshare}/functions
      --enable-scriptdir=#{pkgshare}/scripts
      --enable-site-fndir=#{HOMEBREW_PREFIX}/share/zsh/site-functions
      --enable-site-scriptdir=#{HOMEBREW_PREFIX}/share/zsh/site-scripts
      --enable-runhelpdir=#{pkgshare}/help
      --enable-maildir-support
      --enable-multibyte
      --enable-pcre
      --enable-zsh-secure-free
      --enable-unicode9
      --enable-etcdir=/etc
      --with-tcsetpgrp
    ]

    args << "--enable-cap" if OS.linux?

    system "./configure", *args, *std_configure_args, "DL_EXT=bundle"

    # Do not version installation directories.
    inreplace ["Makefile", "Src/Makefile"],
              "$(libdir)/$(tzsh)/$(VERSION)", "$(libdir)"

    if build.head?
      # disable target install.man, because the required yodl comes neither with macOS nor Homebrew
      # also disable install.runhelp and install.info because they would also fail or have no effect
      system "make", "install.bin", "install.modules", "install.fns"
    else
      system "make", "install"
      system "make", "install.info"

      resource("htmldoc").stage do
        (pkgshare/"htmldoc").install Dir["Doc/*.html"]
      end
    end
  end

  test do
    assert_equal "homebrew", shell_output("#{bin}/zsh -c 'echo homebrew'").chomp
    system bin/"zsh", "-c", "printf -v hello -- '%s'"
    system bin/"zsh", "-c", "zmodload zsh/pcre"
  end
end
