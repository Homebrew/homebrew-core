class Vale < Formula
  desc "Syntax-aware linter for prose"
  homepage "https://vale.sh/"
  url "https://github.com/vale-cli/vale/archive/refs/tags/v3.32.0.tar.gz"
  sha256 "a0b9b8cb49a2df1c3970b21c9a2cb9f86367bb1ba443f81bfcf908d0837479f9"
  license "MIT"

  bottle do
    manifest_sha256 "59d65052943c14aa5fb9d74ffaafb5d078daf7c2cfa07bcad5ad86adca708717"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06efd197d3c3584f519133b9239ba90b8c9826d8dc73f35a98436d00aa950d8d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "06efd197d3c3584f519133b9239ba90b8c9826d8dc73f35a98436d00aa950d8d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "06efd197d3c3584f519133b9239ba90b8c9826d8dc73f35a98436d00aa950d8d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7de13688d0c39fff3c47c82eab7da87ebe3f62b06b7e6693dc25b36b93d2a560"
    sha256 cellar: :any,                 x86_64_linux:      "6732bd368361acc2d317fccc6f883178dd9211c9ae09a475beef60dee533c979"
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
