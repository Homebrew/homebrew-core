class Oxlint < Formula
  desc "High-performance linter for JavaScript and TypeScript written in Rust"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxlint_v1.97.0.tar.gz"
  sha256 "f2e9f6481b096b977d4d0135af18a1ab8bcff3ae2b179ca6009a2a6b091ffc21"
  license "MIT"
  head "https://github.com/oxc-project/oxc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^oxlint_v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b64b4f7fa0e69561484a3a27d7173221c89acb488f6b4cf5cb6227a3919cde53"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da199dab76959b6c522f1effb3f81022f9e76e7bd6dba2f609215c821adc676d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "20cc99d11b3c8e0349c567f7bbfb6d228790f6615e711d9bd8d09a1254f5f8d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac1c372fbe7d4d9bdc55689558540d12f84e58ad4e8ed4ae2c449eb80f4f0f04"
    sha256 cellar: :any,                 arm64_linux:       "50d9ffa66d1474e96a071936288608f4ddc0299f836c2c618afa7fe89340644e"
    sha256 cellar: :any,                 x86_64_linux:      "2e572c206223fd38212e1182e921267bb7508cf0c3a227485000989ba6ae176c"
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
