class ReginaRexx < Formula
  desc "Interpreter for Rexx"
  homepage "https://regina-rexx.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/regina-rexx/regina-rexx/3.9.7/regina-rexx-3.9.7.tar.gz"
  sha256 "f13701ebd542e74d0fc83b2a7876a812b07d21e43400275ed65b1ac860204bd4"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "2450e6c2200042e11e12e0e0159c1b1ba0577c0cc0b3fdd00dd97b55cb1c0ff7"
    sha256 arm64_golden_gate: "5e6ce8921e567b2f7ecf98c4e8a781c5489f2b969b797860ea1fe9b208b94af6"
    sha256 arm64_tahoe:       "d76bfed5b0028c56cafecba2170f782ed8931dd6407df7d000bd96d0efdf8e40"
    sha256 arm64_sequoia:     "d46186cbae2e186143060856047562350893ed578530dc613bf6937d6256fd03"
    sha256 arm64_sonoma:      "bab4ff512b66e827e7da2dcf394cdf82aba419cc239080d869f57d99a2cfa2d5"
    sha256 sonoma:            "8145e5d4412439e1e009aa1f4ed9c38f3a09f98a52d95c2ec1a12f3d44615a06"
    sha256 arm64_linux:       "7af7c2860e82d3491fd3c16780357d93cf5e079faa31818422788639409ef536"
    sha256 x86_64_linux:      "bfd12c2f8bcc5e7a606df315404dd46fe556613c395bb87f0971c7bf7f85e868"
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
