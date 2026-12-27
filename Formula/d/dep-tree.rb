class DepTree < Formula
  desc "Tool for visualizing dependencies between files and enforcing dependency rules"
  homepage "https://github.com/gabotechs/dep-tree"
  url "https://github.com/gabotechs/dep-tree/archive/refs/tags/v0.28.0.tar.gz"
  sha256 "30aa40549dd5f036f008e1c260af59ce340d379c9d6d66e9fef980137017ccc4"
  license "MIT"
  head "https://github.com/gabotechs/dep-tree.git", branch: "main"

  bottle do
    manifest_sha256 "d780115944cd533d3035abff37741b7d4a24fd554a725ff5b4dbf04c6330a42b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "77ec05ff014d9b2da22f0b24a612bbd3b749ea40c1eeec426fa69d9740f093e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "77ec05ff014d9b2da22f0b24a612bbd3b749ea40c1eeec426fa69d9740f093e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77ec05ff014d9b2da22f0b24a612bbd3b749ea40c1eeec426fa69d9740f093e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "523c4df7132b13002ba3e6d69be758315e60e6c2b9f88b15f62418a63c8d4a2f"
    sha256 cellar: :any,                 x86_64_linux:      "fb9d1a8e80115229113cc17152c748dcb2b8697b00389d140cdbcd82e520ea1e"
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
