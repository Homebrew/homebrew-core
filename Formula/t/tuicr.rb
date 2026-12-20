class Tuicr < Formula
  desc "Code review TUI with vim keybindings"
  homepage "https://tuicr.dev/"
  url "https://github.com/agavra/tuicr/archive/refs/tags/v0.31.0.tar.gz"
  sha256 "5f0e9873d950d749ef6e5ac01a64736f81642d1fbd36a2c4d40941885a5621e0"
  license "MIT"
  revision 1
  head "https://github.com/agavra/tuicr.git", branch: "main"

  bottle do
    manifest_sha256 "98026a80f603f7111f124b316078eceee62fc4abde673efd66db09dcc85c1083"
    sha256 cellar: :any, arm64_golden_gate: "e44d94b48bd4f333b42d64ca1991dd48a0a75a6ac0c0821d8a4d8ebfd4d62606"
    sha256 cellar: :any, arm64_tahoe:       "0d1ba9ebed6e95e8fde089a5e3cbc3e1d64a79ef4a226c738952f68ea95b0b27"
    sha256 cellar: :any, arm64_sequoia:     "c29cf319a4fe0f18e3a93e801e3e9ef17ecdc46552f347fc0a4ec398099845c8"
    sha256 cellar: :any, arm64_linux:       "aa13965fcd9eed4a355cccdecd14a04dcacdae4f8dbf9127591332efe46939f5"
    sha256 cellar: :any, x86_64_linux:      "5be4f74d18dcd82d495d612a4d2fbe7111f6fabfa1a6fedf10baeb6ffd984173"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  # Support libgit2 2.0
  patch do
    url "https://github.com/agavra/tuicr/commit/80dab2f9c296bd56db2ce38a537f31f9662adda8.patch?full_index=1"
    sha256 "77c0dbc8fe8fb78a15ceb6ef475d55811cf48d7a44ef25fc55c80514527c3830"
    type :unofficial
    resolves "https://github.com/agavra/tuicr/pull/1121"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    system "git", "init"
    system "git", "config", "user.name", "test"
    system "git", "config", "user.email", "test@example.com"
    (testpath/"test.txt").write("hello world\n")
    system "git", "add", "test.txt"
    system "git", "commit", "-m", "Initial commit"

    assert_equal "[]\n", shell_output("#{bin}/tuicr review list --all")
  end
end
