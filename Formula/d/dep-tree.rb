class DepTree < Formula
  desc "Tool for visualizing dependencies between files and enforcing dependency rules"
  homepage "https://github.com/gabotechs/dep-tree"
  url "https://github.com/gabotechs/dep-tree/archive/refs/tags/v0.26.2.tar.gz"
  sha256 "614aab01a7dfe160ab57bf9918f093174aa200b01f9a0e20687368ee4d37d6a0"
  license "MIT"
  head "https://github.com/gabotechs/dep-tree.git", branch: "main"

  bottle do
    manifest_sha256 "054557979d69bd190c4c2217f1c0da1a8db444fffedab9dc412571d27d6e4c4b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "34c2e09609e10c0a337f9896b126fe1b6da9f19514a8c8905ee54033c40426bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "34c2e09609e10c0a337f9896b126fe1b6da9f19514a8c8905ee54033c40426bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34c2e09609e10c0a337f9896b126fe1b6da9f19514a8c8905ee54033c40426bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7e242da6362d6c2b210be35338cde1df41a2effc0553bc512ea89b19c7b34a67"
    sha256 cellar: :any,                 x86_64_linux:      "f9edcb7dcab622a1607b0395a3b26bf7a31c96de2f661987af682fdb3d282f32"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"foo.js").write <<~JS
      import { bar } from './bar'
    JS
    (testpath/"bar.js").write <<~JS
      export const bar = 'bar'
    JS
    (testpath/"package.json").write <<~JSON
      { "name": "foo" }
    JSON
    expected = <<~JSON
      {
        "tree": {
          "foo.js": {
            "bar.js": null
          }
        },
        "circularDependencies": [],
        "errors": {}
      }
    JSON

    assert_equal expected, shell_output("#{bin}/dep-tree tree --json #{testpath}/foo.js")
  end
end
