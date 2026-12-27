class DepTree < Formula
  desc "Tool for visualizing dependencies between files and enforcing dependency rules"
  homepage "https://github.com/gabotechs/dep-tree"
  url "https://github.com/gabotechs/dep-tree/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "7550b11a37c2b91f339d4f724df7d39f5f656649cffcac969c4ae8154870c608"
  license "MIT"
  head "https://github.com/gabotechs/dep-tree.git", branch: "main"

  bottle do
    manifest_sha256 "4817b7b93a9d709411633c169eaac1b228daa0ee6c70e29b1f6c6ece37359aa7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2760de0bf4936719623dd4e225d9d445d978880ea8d223f85e913cee3a9e279e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2760de0bf4936719623dd4e225d9d445d978880ea8d223f85e913cee3a9e279e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2760de0bf4936719623dd4e225d9d445d978880ea8d223f85e913cee3a9e279e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "852ea25a62d1777aee53c1cbcc94ec200c0514e90731733787446da6a511fc7d"
    sha256 cellar: :any,                 x86_64_linux:      "0298b5e0898019def7bfbcd723a3f0e3b4f2c85934e7885e5c8e127795511d8d"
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
