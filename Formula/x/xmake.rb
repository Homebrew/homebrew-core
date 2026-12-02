class Xmake < Formula
  desc "Cross-platform build utility based on Lua"
  homepage "https://xmake.io/"
  url "https://github.com/xmake-io/xmake/releases/download/v3.1.3/xmake-v3.1.3.tar.gz"
  sha256 "b995cc16378bc826661537e1caed2d5b9c25d10581370e80086670b85d6b71ed"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/xmake-io/xmake.git", branch: "dev"

  bottle do
    manifest_sha256 "d1093c76195bd358f96c756f5cc1d8cdbb6c8686e7eeedaafbc93017fe42bc42"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "baecdf5dfd296ac416d71d5f9ab7bb2118b40d386a9aa523523e5f2cb7c41643"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ffe107d2e9ec03f24cb9ab4e28d00d1e887e0af98c6d510473bdf733ecec8fc5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d1628d033daf87af1acddcae95ea097ee9c8a596661fb88f5922aabdc4a09f9"
    sha256 cellar: :any,                 arm64_linux:       "7dc8d4d7ac380f8f382d343e1e056a78c76363565e0a823971330ce0ba2f344b"
    sha256 cellar: :any,                 x86_64_linux:      "2fa52e1ee5557e24046c4a77ac8ce8d1faa525b64da87ee0454ad3e59c2a7abc"
  end

  uses_from_macos "ncurses"

  on_linux do
    depends_on "readline"
  end

  deny_network_access!

  def install
    system "./configure"
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    ENV.delete "CPATH"
    system bin/"xmake", "create", "test"
    cd "test" do
      system bin/"xmake"
      assert_equal "hello world!", shell_output("#{bin}/xmake run").chomp
    end
  end
end
