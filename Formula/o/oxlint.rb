class Oxlint < Formula
  desc "High-performance linter for JavaScript and TypeScript written in Rust"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxlint_v1.100.0.tar.gz"
  sha256 "d135cbb048447029b5e7520d41e2ea398bb8527cdfd0b0272d1ab4410fb186a3"
  license "MIT"
  head "https://github.com/oxc-project/oxc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^oxlint_v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3be2aceb26903c2137751f7f96164de168091b44285407ed330c876879b726bd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c0c44f667d6ab876c9a359e37046a98561d7a4017417533dcd8fa4c30292e8a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5abbba5f215678528219e35d2af548e31896ae3abdfbc88609f40cccdb16bda9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77b27cf8e66546f38455f62ed32dd55e24e6b8007d39ab59172456d72ca66191"
    sha256 cellar: :any,                 arm64_linux:       "d14f6fd0b738ddcd1fbd07e7acd415e2eefbb3e98751c61aee0cc487a75af0e3"
    sha256 cellar: :any,                 x86_64_linux:      "8de43bf75f1b83fa56d6d9fb4bc6dc996414017acc5b1a7b8f0e00bf2b2b0801"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/oxlint")
  end

  test do
    (testpath/"test.js").write "const x = 1;"
    output = shell_output("#{bin}/oxlint test.js 2>&1")
    assert_match "Variable 'x' is declared but never used", output

    assert_match version.to_s, shell_output("#{bin}/oxlint --version")
  end
end
