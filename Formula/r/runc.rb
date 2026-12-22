class Runc < Formula
  desc "CLI tool for spawning and running containers according to the OCI specification"
  homepage "https://github.com/opencontainers/runc"
  url "https://github.com/opencontainers/runc/releases/download/v1.6.1/runc-1.6.1.tar.xz"
  sha256 "4b42cc153f4b092ef0b0b316d586e1c6c4f3549943edbf1676280044a9b6c75c"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/opencontainers/runc.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "455c89253ac571682be28decb65896771321c733ad3f7b1253b246d0bcb45301"
    sha256 cellar: :any, arm64_linux:  "1c68e61057644264165e6710e8a80497b3f4cfe871e9e3f60ef7b8376abf453b"
    sha256 cellar: :any, x86_64_linux: "5b5d3b498cdee6050728ca6ac310c4a0866bb8eaa19916f50f5dcdd1e4071307"
  end

  depends_on "go" => :build
  depends_on "go-md2man" => :build
  depends_on "pkgconf" => :build
  depends_on "libpathrs"
  depends_on "libseccomp"
  depends_on :linux

  deny_network_access!

  def install
    ENV.O0 # https://github.com/Homebrew/brew/issues/14763
    system "make"
    system "make", "install", "install-man", "PREFIX=#{prefix}"
    bash_completion.install "contrib/completions/bash/runc"
  end

  test do
    system sbin/"runc", "spec", "--bundle", testpath
    assert_path_exists testpath/"config.json"
  end
end
