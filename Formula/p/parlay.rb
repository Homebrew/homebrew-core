class Parlay < Formula
  desc "Enrich SBOMs with data from third party services"
  homepage "https://github.com/snyk/parlay"
  url "https://github.com/snyk/parlay/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "6954805fc941ba59be1f50218665924f1dcb7aeae173fdbe6680cfb75fa96fba"
  license "Apache-2.0"
  head "https://github.com/snyk/parlay.git", branch: "main"

  bottle do
    manifest_sha256 "c4616ca4167f58880c5ca832840b40a43b4b35d538370d764b88229910ea3fc0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f489bfdd0cef8da935dda4e2ceffc03060ee0cf9a22d137c02ed73fef0d1b060"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f489bfdd0cef8da935dda4e2ceffc03060ee0cf9a22d137c02ed73fef0d1b060"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f489bfdd0cef8da935dda4e2ceffc03060ee0cf9a22d137c02ed73fef0d1b060"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "838d607441927dce02d73d29d4a96ff957a646a9c683058558032426614596c8"
    sha256 cellar: :any,                 x86_64_linux:      "a7b8776d543440025ff563c22e29b540900eb52ff2d4be0139eb0d9835c70486"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/snyk/parlay/internal/commands.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"parlay", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/parlay --version")

    # test sbom data from https://github.com/snyk/parlay/blob/main/README.md?plain=1#L82
    (testpath/"sbom.spdx.json").write <<~JSON
      {
        "spdxVersion": "SPDX-2.3",
        "dataLicense": "CC0-1.0",
        "SPDXID": "SPDXRef-DOCUMENT",
        "name": "Example SPDX Document",
        "documentNamespace": "https://spdx.org/spdxdocs/example-spdx-document",
        "packages": [
          {
            "name": "concat-map",
            "SPDXID": "SPDXRef-7-concat-map-0.0.1",
            "versionInfo": "0.0.1",
            "downloadLocation": "NOASSERTION",
            "copyrightText": "NOASSERTION",
            "externalRefs": [
              {
                "referenceCategory": "PACKAGE-MANAGER",
                "referenceType": "purl",
                "referenceLocator": "pkg:npm/concat-map@0.0.1"
              }
            ]
          }
        ]
      }
    JSON

    # enrich the SBOM with ecosyste.ms data
    enriched_output = shell_output("#{bin}/parlay ecosystems enrich sbom.spdx.json")
    enriched_json = JSON.parse(enriched_output)

    package = enriched_json["packages"].first
    assert_equal "https://github.com/ljharb/concat-map#readme", package["homepage"]
    assert_equal "MIT", package["licenseConcluded"]
    assert_equal "concatenative mapdashery", package["description"]
  end
end
