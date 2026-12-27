class Ratify < Formula
  desc "Artifact Ratification Framework"
  homepage "https://ratify.dev"
  url "https://github.com/notaryproject/ratify/archive/refs/tags/v1.4.10.tar.gz"
  sha256 "8906f61e40f685519f07a188b6f1b1f91bf6d40685f5826438be6af40f6c047b"
  license "Apache-2.0"
  head "https://github.com/notaryproject/ratify.git", branch: "main"

  # Upstream moves the tag until a release is finally made and marked as latest,
  # so we have to use the `GithubLatest` strategy to avoid picking up a pre-release.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2b3aae570edbf968dd221feedefab1a79d383e2e83ab34a026dc8348d7a98a35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "07c8b0fa86b71420055150cca38062a92c356e95ebb3f2d1ba42235acee1fddd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f50ad4f2c776e0378ee6de53f9ae41763f7241ebf4ce921594c9ebe4ca72956"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c41489fdffba8e82f95f305c9a3fb0e4274c67a23259ce423fb12aa5d7c4618"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "721f4bb0720da07fd57011c64d1c55a6fc23a82db2180372708c834ccc4781e3"
    sha256 cellar: :any,                 x86_64_linux:      "5774f3ffcd80b2877fe6cacac9666ec69417a3d943d4ad32eb2f114cc328ec39"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/ratify-project/ratify/internal/version.GitTag=#{version}
      -X github.com/ratify-project/ratify/internal/version.GitCommitHash=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/ratify"

    generate_completions_from_executable(bin/"ratify", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ratify version")

    test_config = testpath/"ratify.json"
    test_config.write <<~JSON
      {
        "store": {
          "stores": [
            {
              "name": "example-artifact",
              "type": "oras",
              "settings": {}
            }
          ]
        },
        "policy": {
          "policies": []
        },
        "verifier": {
          "verifiers": []
        },
        "executor": {},
        "logger": {
          "level": "info"
        }
      }
    JSON

    example_subject = "example.com/artifact:latest"
    output = shell_output("#{bin}/ratify verify --config #{test_config} --subject #{example_subject} 2>&1", 1)
    assert_match "referrer store config should have at least one store", output
  end
end
