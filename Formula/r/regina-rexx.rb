class ReginaRexx < Formula
  desc "Interpreter for Rexx"
  homepage "https://regina-rexx.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/regina-rexx/regina-rexx/3.9.7/regina-rexx-3.9.7.tar.gz"
  sha256 "f13701ebd542e74d0fc83b2a7876a812b07d21e43400275ed65b1ac860204bd4"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 2
    manifest_sha256 "957bd1e9e15ed122e8182c7f3366e090c039ef4c60a237f4cadb0a89b31c7c41"
    sha256 arm64_golden_gate: "3dc4c62dbd862a94b1fdf0cacdede3da58ad331d6ca93570e5cea44179647089"
    sha256 arm64_tahoe:       "a143a1843bbe4e614624bfd260ee83d160bf46f570082419cd74544e61b19f4f"
    sha256 arm64_sequoia:     "1e7dc6180b4a61f84f574ce658fb73fd873674a8b699f8cdc4f47861a43c6faf"
    sha256 arm64_linux:       "f5f907ddea010fa618c946945158a61ec21b177b2ce42c95b20cf61735ae8cd2"
    sha256 x86_64_linux:      "3ed9adad3c6587a6be810d8b66cb6cec8503cb01192fa608e64a46d5dc7ebbb4"
  end

  uses_from_macos "libxcrypt"

  deny_network_access!

  def install
    ENV.deparallelize # No core usage for you, otherwise race condition = missing files.

    install_addon_dir = lib/"regina-rexx/addons"
    addon_dir = HOMEBREW_PREFIX/install_addon_dir.relative_path_from(prefix)
    system "./configure", "--with-addon-dir=#{addon_dir}",
                          "--with-brew-addon-dir=#{install_addon_dir}",
                          *std_configure_args
    system "make"

    install_targets = OS.mac? ? ["installbase", "installbrewlib"] : ["install", "addonsdir=#{install_addon_dir}"]
    system "make", *install_targets
  end

  test do
    (testpath/"test").write <<~EOS
      #!#{bin}/regina
      Parse Version ver
      Say ver
    EOS
    chmod 0755, testpath/"test"
    assert_match version.to_s, shell_output(testpath/"test")
  end
end
