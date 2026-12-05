class Vale < Formula
  desc "Syntax-aware linter for prose"
  homepage "https://vale.sh/"
  url "https://github.com/vale-cli/vale/archive/refs/tags/v3.30.0.tar.gz"
  sha256 "d419a3022d3107748ab1dcd6ba579b414a67046aced1998af90ae588dd2c748c"
  license "MIT"

  bottle do
    manifest_sha256 "f78b5e10de01c8c69299dc2b515a3729d6b25079ecbff56a2a30883d1408f172"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7d756c314edec8ace55848d37845abebd23129a6f65909c61726ee9a099076a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a7d756c314edec8ace55848d37845abebd23129a6f65909c61726ee9a099076a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a7d756c314edec8ace55848d37845abebd23129a6f65909c61726ee9a099076a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f77783e4d043ea3d7d96609d64467c2737bfe073f5847ee900b26c7d993d91d1"
    sha256 cellar: :any,                 x86_64_linux:      "494665d1f4e670375110c7e2ca449bd30a69c3de448c6bf84fa410b14cd54935"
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
