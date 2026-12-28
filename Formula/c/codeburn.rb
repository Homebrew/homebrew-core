class Codeburn < Formula
  desc "See where your AI coding tokens go - by task, tool, model, and project"
  homepage "https://codeburn.app/"
  url "https://registry.npmjs.org/codeburn/-/codeburn-0.10.0.tgz"
  sha256 "a482d6ea2819166e82128188cc7f1ce306200e933507e716db12c75976208949"
  license "MIT"

  bottle do
    manifest_sha256 "d23ab60aa15eae76ccba244fbc0ee79d3bbcf4588013b5933b38c37c2973786d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5c30a84aa0082d061f44bcfdf3c5052300ca633334f83a309a134faddfad0b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5c30a84aa0082d061f44bcfdf3c5052300ca633334f83a309a134faddfad0b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5c30a84aa0082d061f44bcfdf3c5052300ca633334f83a309a134faddfad0b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "163a8c6724fb48f2cb3f649f9f820aac2f941cb2213225186c1b8ef931bbe18c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "163a8c6724fb48f2cb3f649f9f820aac2f941cb2213225186c1b8ef931bbe18c"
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
