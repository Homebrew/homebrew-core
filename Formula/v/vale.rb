class Vale < Formula
  desc "Syntax-aware linter for prose"
  homepage "https://vale.sh/"
  url "https://github.com/vale-cli/vale/archive/refs/tags/v3.34.0.tar.gz"
  sha256 "314ad7ad5188ee15935399af067c842c3b52508454083a3e8c067b801b09d989"
  license "MIT"

  bottle do
    manifest_sha256 "3576f66fc8ccdd9d10714d98b9df960b3261aa9d2a6fe8c528c6d6146e750d91"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e3e29a4636b4f6abdcafc01ca4a8180b2e13227803467f419c3196ca6410219"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e3e29a4636b4f6abdcafc01ca4a8180b2e13227803467f419c3196ca6410219"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e3e29a4636b4f6abdcafc01ca4a8180b2e13227803467f419c3196ca6410219"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eaff624b8d83259802133bda8f5f0fa3d1d0907f6b6e474a638d2b309be8c67e"
    sha256 cellar: :any,                 x86_64_linux:      "cc2ac06b7735570469425a176c49985a8ef89399ba78571ffbf873b4d2a41137"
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
