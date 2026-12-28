class DepTree < Formula
  desc "Tool for visualizing dependencies between files and enforcing dependency rules"
  homepage "https://github.com/gabotechs/dep-tree"
  url "https://github.com/gabotechs/dep-tree/archive/refs/tags/v0.29.0.tar.gz"
  sha256 "7b53208f3dab16a5c8f72513dc42a2e4c65b07162b08cd3644ab327239139cd6"
  license "MIT"
  head "https://github.com/gabotechs/dep-tree.git", branch: "main"

  bottle do
    manifest_sha256 "defb2420774d6f06f808986e562440762addac6943b8bdeb1622db93047662b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b703ba8cc9abdf05c8873a369e5fe3a33d87119b4e0132e643122ec58759ca5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b703ba8cc9abdf05c8873a369e5fe3a33d87119b4e0132e643122ec58759ca5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b703ba8cc9abdf05c8873a369e5fe3a33d87119b4e0132e643122ec58759ca5b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c71ca1aed7a88a79368ac5739c2b90a4183384526bbb0d5b364ca1444a13dac1"
    sha256 cellar: :any,                 x86_64_linux:      "f0cbb696a9cf406a2529f669b3cc0b2fa52e0657eba9a1c8084c345cc54db1f3"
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
