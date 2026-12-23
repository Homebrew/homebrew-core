class Vale < Formula
  desc "Syntax-aware linter for prose"
  homepage "https://vale.sh/"
  url "https://github.com/vale-cli/vale/archive/refs/tags/v3.33.1.tar.gz"
  sha256 "2924c5cd135ed7f385b9b43c491f6912c87a673a6873d6465eb8fbafa2ebea62"
  license "MIT"

  bottle do
    manifest_sha256 "8fc69e37aac4298dbb7cf048c58e39587b41f020d3dd39b0d3e23c3a4dedc47b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce77d3acaaf2f6dce062ccf5b3bb102e08144c3fea7b5a12b2bd14ce2733cbb9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ce77d3acaaf2f6dce062ccf5b3bb102e08144c3fea7b5a12b2bd14ce2733cbb9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ce77d3acaaf2f6dce062ccf5b3bb102e08144c3fea7b5a12b2bd14ce2733cbb9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cf9f67727282107fec4f34aafbc1dae2203a5c141d376b882ac40ada3f88c80a"
    sha256 cellar: :any,                 x86_64_linux:      "ecb41a82d70c5c23328a901f38574b65cf060a4ef8cb7d16cb10273fde3ce369"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/vale"
  end

  test do
    mkdir_p "styles/demo"
    (testpath/"styles/demo/HeadingStartsWithCapital.yml").write <<~YAML
      extends: capitalization
      message: "'%s' should be in title case"
      level: warning
      scope: heading.h1
      match: $title
    YAML

    (testpath/"vale.ini").write <<~INI
      StylesPath = styles
      [*.md]
      BasedOnStyles = demo
    INI

    (testpath/"document.md").write("# heading is not capitalized")

    output = shell_output("#{bin}/vale --config=#{testpath}/vale.ini #{testpath}/document.md 2>&1")
    assert_match(/✖ .*0 errors.*, .*1 warning.* and .*0 suggestions.* in 1 file\./, output)
  end
end
