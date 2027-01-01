class Vale < Formula
  desc "Syntax-aware linter for prose"
  homepage "https://vale.sh/"
  url "https://github.com/vale-cli/vale/archive/refs/tags/v3.34.0.tar.gz"
  sha256 "314ad7ad5188ee15935399af067c842c3b52508454083a3e8c067b801b09d989"
  license "MIT"

  bottle do
    manifest_sha256 "1f07831c7e0d80b969df52d43ce8fa09ff7e70d5a653d803060aa2f108d2efef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f79e632423d8f4b2ccdc13d006e5d80a20ef75eb6f6336e73597a43b11282927"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f79e632423d8f4b2ccdc13d006e5d80a20ef75eb6f6336e73597a43b11282927"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f79e632423d8f4b2ccdc13d006e5d80a20ef75eb6f6336e73597a43b11282927"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b8bdb8a3c0e3dc3653cd075495f27c6fff5ff9fd43ef0b1d89f5261d974525a"
    sha256 cellar: :any,                 x86_64_linux:      "627a102bb6ea846d75884631cd32230d5633ba3db2d6753c813b36e6a24b113c"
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
