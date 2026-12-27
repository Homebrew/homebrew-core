class DepTree < Formula
  desc "Tool for visualizing dependencies between files and enforcing dependency rules"
  homepage "https://github.com/gabotechs/dep-tree"
  url "https://github.com/gabotechs/dep-tree/archive/refs/tags/v0.26.8.tar.gz"
  sha256 "470bdd8bb2b029221a67fc1ae5c6115be588fb3893d30bfc974e99c0e0a98449"
  license "MIT"
  head "https://github.com/gabotechs/dep-tree.git", branch: "main"

  bottle do
    manifest_sha256 "666fcb67c899afa211368a3c5cee2a4dcaff442e8afa5cfb1c1b0c17e83dd9fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c5465371dc8203dbd07259961cd3907990d82e1ecac2ff90246cdd4fe4408ddf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c5465371dc8203dbd07259961cd3907990d82e1ecac2ff90246cdd4fe4408ddf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c5465371dc8203dbd07259961cd3907990d82e1ecac2ff90246cdd4fe4408ddf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1b851c75256b85a894fc3c751a637ed6916e04c4bd8294ae4d5a65a8028ebb9b"
    sha256 cellar: :any,                 x86_64_linux:      "0785fcab638389fa2c775e18f004a68e9ba6264bd3b4f61d68923099bb7fefd8"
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
