class Buildapp < Formula
  desc "Creates executables with SBCL"
  homepage "https://www.xach.com/lisp/buildapp/"
  url "https://github.com/xach/buildapp/archive/refs/tags/release-1.5.6.tar.gz"
  sha256 "d77fb6c151605da660b909af058206f7fe7d9faf972e2c30876d42cb03d6a3ed"
  license "BSD-2-Clause"
  revision 9
  head "https://github.com/xach/buildapp.git", branch: "master"

  bottle do
    manifest_sha256 "4d685216ae3033e97560db6e4e51a1d497ee4b7992e13074c3a3e85f51cea59f"
    sha256               arm64_golden_gate: "5b6718bd5c374f3427cbdf3f5a46abd47dbddcbf5dfc04a8d6e7ececbecc5f20"
    sha256               arm64_tahoe:       "1cd3489d26e1f7ed88388cd1da344bedacc56a4fb666c01c71074d977d25eb05"
    sha256               arm64_sequoia:     "062e4fcc1abfdb65549674ef83050163f078168465d10df1fcc3566ee00e3ead"
    sha256 cellar: :any, arm64_linux:       "45967f268bcc216e39fe8b2ec3e9688d022a721252323c91ba6f713933f6ba3e"
    sha256 cellar: :any, x86_64_linux:      "0bbbaeb433e8c262f48378e1aeb13d3fa31a0a755003bb59748212b772517de2"
  end

  depends_on "sbcl"
  depends_on "zstd"

  deny_network_access!

  def install
    bin.mkpath
    system "make", "install", "DESTDIR=#{prefix}"

    # Work around patchelf corrupting the SBCL core which is appended to binary
    # TODO: Find a better way to handle this in brew, either automatically or via DSL
    if OS.linux? && build.bottle?
      cp bin/"buildapp", prefix
      Utils::Gzip.compress(prefix/"buildapp")
    end
  end

  post_install_steps do
    install_gzipped_executable "buildapp.gz", "bin/buildapp"
  end

  test do
    code = <<~LISP
      (defun f (a) (declare (ignore a)) (write-line "Hello, homebrew"))
    LISP
    system bin/"buildapp", "--eval", code, "--entry", "f", "--output", "t"
    assert_equal "Hello, homebrew\n", shell_output("./t")
  end
end
