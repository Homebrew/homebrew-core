class Oxlint < Formula
  desc "High-performance linter for JavaScript and TypeScript written in Rust"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxlint_v1.98.0.tar.gz"
  sha256 "c8925eff31147e502661f3dd0f2408bd9d0e835d237d48d1c447d52ba0dbeccb"
  license "MIT"
  head "https://github.com/oxc-project/oxc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^oxlint_v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5af6503fbb4f7b10a4ff42cf7562e5894568e4382a2a2f4c91d1783294e410b5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "690b454bcc9af81b83a1d2192794b344b543306bc56448ed6efe4149a42d8903"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0eb53569b67426c40fb346ef54f11e1e3e0d17922d67f3ec8f53c0ac33b3a788"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c32ce6346818f3781ce643000dc06e414543934f1fab9467553047cbd8fb3a7d"
    sha256 cellar: :any,                 arm64_linux:       "16c04bdc3e4175c42982b9c90da5e397eadbc10da1dddc7a70402fbd7b17c091"
    sha256 cellar: :any,                 x86_64_linux:      "3b704e61cdcf7f28cc79106fde4a4390b607d176f0753efae32b597df108b382"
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
