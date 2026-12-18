class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.192.0.crate"
  sha256 "b6c1e96d9d1af5165f2dc1a965bc98a3250c3d6fab36361d68c52c9915fe8a3a"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "56cbfe9eba2eca300c64c96d6d546070745a000023c4db9427744d78b515e4ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35bbc416921ce3c1ec6f750f82cf5eb609b7697a7ef7b4c4f26af51e50d9e313"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d67dc3be3c8c3b9309c85367f38fbece84821fea956f9d987125c7043823971b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b863680f40b969b84e4c8431277f9a21c34ff3bb10cf59750a4e2af078903bad"
    sha256 cellar: :any,                 arm64_linux:       "447d3bfc4e4f9c582273e74319a12afe486f6e1cbd2430aec342ac269b8e9305"
    sha256 cellar: :any,                 x86_64_linux:      "1cdf751cfa78786f3f466dfe5be692e81c44b5469e79a039847b4490c5e9e56d"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "ripgrep"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vtcode --version")

    ENV["OPENAI_API_KEY"] = "test"
    output = shell_output("#{bin}/vtcode models list --provider openai")
    assert_match "OPENAI", output
  end
end
