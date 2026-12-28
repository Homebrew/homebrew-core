class Codeburn < Formula
  desc "See where your AI coding tokens go - by task, tool, model, and project"
  homepage "https://codeburn.app/"
  url "https://registry.npmjs.org/codeburn/-/codeburn-0.10.0.tgz"
  sha256 "a482d6ea2819166e82128188cc7f1ce306200e933507e716db12c75976208949"
  license "MIT"

  bottle do
    manifest_sha256 "8ef6a17ddcb8085c9e2995b35eb192470e2085be14e13464871297d1b4625751"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6564473773f439cedcd596ad50e04658bf971995426860d2d3a541b4d6e33957"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6564473773f439cedcd596ad50e04658bf971995426860d2d3a541b4d6e33957"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6564473773f439cedcd596ad50e04658bf971995426860d2d3a541b4d6e33957"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78a48ff05d6524c61c109e2c869e75f329d2501c7827a41ec6547765f9f86cdd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "78a48ff05d6524c61c109e2c869e75f329d2501c7827a41ec6547765f9f86cdd"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/*"]
  end

  test do
    output = shell_output("#{bin}/codeburn report --period today --format json")
    assert_match "\"generated\"", output
    assert_match "\"period\":", output
    assert_match "\"overview\"", output
  end
end
