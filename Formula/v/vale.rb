class Vale < Formula
  desc "Syntax-aware linter for prose"
  homepage "https://vale.sh/"
  url "https://github.com/vale-cli/vale/archive/refs/tags/v3.31.0.tar.gz"
  sha256 "9c304571bedd8a244e4b2cc95b8ce591a40a0aa831add6bd3dc4a0dc4493892a"
  license "MIT"

  bottle do
    manifest_sha256 "2e65ffa3833678ec285650d4314bb088a42a933cd906a6711a37711e26c18760"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "caf60b90f3b2615a2975a24fec8b9800ac6ab87366a08695d4576359d09e3372"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "caf60b90f3b2615a2975a24fec8b9800ac6ab87366a08695d4576359d09e3372"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "caf60b90f3b2615a2975a24fec8b9800ac6ab87366a08695d4576359d09e3372"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e1905f0d0e582d3b2df7afcfd0ad419f81ed5b0e4cc38b6cef9645421c808c4"
    sha256 cellar: :any,                 x86_64_linux:      "44f2c2238e3b5569edf1cd7404617536912138ec62b7ae8567fce585cc2daedb"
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
