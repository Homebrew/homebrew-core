class Vtcode < Formula
  desc "CLI Semantic Coding Agent"
  homepage "https://vinhnx.github.io"
  url "https://static.crates.io/crates/vtcode/vtcode-0.188.0.crate"
  sha256 "e8e16944aefba52f695a9b77e2c36c1a817eefec3f5b4c17ae1cbac30fb790a4"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/vinhnx/vtcode.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "aa463422a19b2d98f9b16a77956e4757769157749a93c1ebd31d745b7378a866"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "22409b5dcccd59c1e6feac2130a20e6c54d8299579206a8917f5fe0a056359cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8c272526a6d6aa1c4356ced306df885f9e9ab65f345e750929497e56eac0d60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "98ffa23b9be55758979487aa0067c3f0df51326a4d085208c59b2637d905dd86"
    sha256 cellar: :any,                 arm64_linux:       "89092d8c8e240bcc02fc5f29e7b6ccf49dd2a053adfea4b7247e88cbd4055616"
    sha256 cellar: :any,                 x86_64_linux:      "6261552f3e4fe54d462ef5deebc742f4a88a4a4d2623c808dd1b9a9168b1b704"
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
