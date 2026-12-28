class CliPrintingPress < Formula
  desc "Generate Go CLIs and MCP servers from OpenAPI specs and API docs"
  homepage "https://github.com/mvanhorn/cli-printing-press"
  url "https://github.com/mvanhorn/cli-printing-press/archive/refs/tags/v4.36.2.tar.gz"
  sha256 "9e36687b715ab9224c3a1ce728f48b4940bb9ac7f471bf48a1933c1e77f005d9"
  license "MIT"
  head "https://github.com/mvanhorn/cli-printing-press.git", branch: "main"

  bottle do
    manifest_sha256 "79626fa964f4d365af1197eb5631cbca0d9d5bc37d67d153f7f7c469e6846600"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5401900a7d31a553ea7c4eba3417c0f4a4b6fdc6048ac4b2e0593f82b1b79c93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5401900a7d31a553ea7c4eba3417c0f4a4b6fdc6048ac4b2e0593f82b1b79c93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5401900a7d31a553ea7c4eba3417c0f4a4b6fdc6048ac4b2e0593f82b1b79c93"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6f6c0f0ed17fdf997c46d562c266363921b85fcbeaaeec8c28b4840a76047442"
    sha256 cellar: :any,                 x86_64_linux:      "dcd437a91c7e36e16310f38d21ca11ffd25a1096666ca9fb64b8b6820718cf56"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/mvanhorn/cli-printing-press/v#{version.major}/internal/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/cli-printing-press"

    generate_completions_from_executable(bin/"cli-printing-press", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cli-printing-press --version")

    (testpath/"spec.yaml").write <<~YAML
      openapi: 3.0.0
      info:
        title: Pets
        version: 1.0.0
      servers:
        - url: https://api.example.com
      paths:
        /pets:
          get:
            operationId: listPets
            summary: List pets
            responses:
              "200":
                description: OK
    YAML

    system bin/"cli-printing-press", "generate", "--spec", "spec.yaml", "--name", "pets",
           "--output", testpath/"pets", "--validate=false"
    assert_match "module pets-pp-cli", (testpath/"pets/go.mod").read
    assert_match "List pets", (testpath/"pets/internal/cli/promoted_pets.go").read
  end
end
