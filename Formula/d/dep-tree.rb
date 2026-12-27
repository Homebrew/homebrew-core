class DepTree < Formula
  desc "Tool for visualizing dependencies between files and enforcing dependency rules"
  homepage "https://github.com/gabotechs/dep-tree"
  url "https://github.com/gabotechs/dep-tree/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "a6206af2fa84a9986d735a8a63b462bc16db762e6b53388bf551fd0a06c5421c"
  license "MIT"
  head "https://github.com/gabotechs/dep-tree.git", branch: "main"

  bottle do
    manifest_sha256 "94487ee9fee47f71c5a18100f0f2ff80d68d3bee24f9ff32ec5d1b7e48cac1a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "649c299e8f1e19a1bc56fe4493e42ea5eda8d76e08b812369a23199b32b2ea3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "649c299e8f1e19a1bc56fe4493e42ea5eda8d76e08b812369a23199b32b2ea3c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "649c299e8f1e19a1bc56fe4493e42ea5eda8d76e08b812369a23199b32b2ea3c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "329036338a00aae46b7be90318a8d20d4fe0baff60b203eff4581da74978551b"
    sha256 cellar: :any,                 x86_64_linux:      "f7263b8c8491d402141586bd0a1350318cac877d1df3590166e08a1e26f44213"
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
