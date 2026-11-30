class Oxlint < Formula
  desc "High-performance linter for JavaScript and TypeScript written in Rust"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxlint_v1.96.0.tar.gz"
  sha256 "60829396fe27619093e3f711cad6159fbf7f13f5dd53b54fd1c5ffea970f0ecb"
  license "MIT"
  head "https://github.com/oxc-project/oxc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^oxlint_v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d3cfeab5c7c22dbd09c545f36f3a7622532b2f9fd208913add535fd43f397881"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "165c0aad7579bb9eff183311700eb1b2f9482a2e0934db8eed655bf93b0fd6bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00a09862ac55cd612085a43fbb77c2ae7c7beae449664def295f2ffbf0006636"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "509cf61380b8c5cb60b911f61c5b2430b6bedc632b1b9e473ed2d973ae79fb03"
    sha256 cellar: :any,                 arm64_linux:       "e9c4054ef05a6a42bded6b8c3d562c2e42a252a7d83cb17cdf28c90fb988dd38"
    sha256 cellar: :any,                 x86_64_linux:      "a529a6224193481dd9f2218e9725e0a06f1bbda5b3ded4a865ac55644320fb84"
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
