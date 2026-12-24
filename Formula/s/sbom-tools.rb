class SbomTools < Formula
  desc "SBOM multi-tool: diff, quality, compliance, vulnerability tracking, VEXes, etc."
  homepage "https://sbom.tools"
  url "https://github.com/sbom-tool/sbom-tools/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "938a550846b86778eb4d2255da79f794c14cece28f7e438f4da481c024dc121b"
  license "MIT"
  head "https://github.com/sbom-tool/sbom-tools.git", branch: "main"

  bottle do
    manifest_sha256 "39d59fe883e222cfc1761a7e394076d8d636cce919f31e7a7c9e1d55b26cc535"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2382a8eb5aa8d4875cbaf0c462e6fd4a868fdae204ed3e4b0a44ef1c22f0288d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4995da18c5e127ef374769fa4a5a7ce8f0d9fd3947517ce3d269d3eaa04546a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e66c0f343b4dcd1fa6be9bc046d301863200b0f3e129fc8227ca14b444b3aea"
    sha256 cellar: :any,                 arm64_linux:       "de8569a1732ee5e60fe6fe78b4414c86728afd12aa85ac6b344b2f4d43e319c9"
    sha256 cellar: :any,                 x86_64_linux:      "fbfd16d36e6e1e3f9c6b26e0c49669f4d4535da40596ed9c0dbdf63e62e7384e"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable bin/"sbom-tools", "completions",
                                         shells: [:bash, :zsh, :fish, :pwsh]
    (man1/"sbom-tools.1").write Utils.safe_popen_read(bin/"sbom-tools", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sbom-tools --version") unless build.head?

    (testpath/"old.cdx.json").write <<~JSON
      {
        "bomFormat": "CycloneDX",
        "specVersion": "1.5",
        "components": [
          { "type": "library", "name": "lodash", "version": "4.17.20" }
        ]
      }
    JSON
    (testpath/"new.cdx.json").write <<~JSON
      {
        "bomFormat": "CycloneDX",
        "specVersion": "1.5",
        "components": [
          { "type": "library", "name": "lodash", "version": "4.17.21" },
          { "type": "library", "name": "axios", "version": "1.6.0" }
        ],
        "vulnerabilities": [
          { "id": "CVE-2024-39338", "affects": [{ "ref": "axios" }] }
        ]
      }
    JSON

    output = shell_output("#{bin}/sbom-tools diff old.cdx.json new.cdx.json --fail-on-vuln --output=json", 2)
    expected_component_diff = { "added" => 1, "removed" => 0, "modified" => 1, "renamed" => 0 }
    assert_equal expected_component_diff, JSON.parse(output)["summary"]["components"]
    assert_equal 1, JSON.parse(output)["summary"]["vulnerabilities"]["introduced"]

    output = shell_output("#{bin}/sbom-tools quality old.cdx.json --profile=security --min-score=90", 1)
    assert_match "Grade: F", output

    output = shell_output("#{bin}/sbom-tools validate new.cdx.json --standard=ntia", 1)
    assert_match "NON-COMPLIANT", output
  end
end
