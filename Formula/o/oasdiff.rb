class Oasdiff < Formula
  desc "OpenAPI Diff and Breaking Changes"
  homepage "https://www.oasdiff.com/"
  url "https://github.com/oasdiff/oasdiff/archive/refs/tags/v1.45.0.tar.gz"
  sha256 "0b236d10273e1ebb8fb430fb69ec81aa540c6f3b3bac174a4b00d67cd26ed03e"
  license "Apache-2.0"
  head "https://github.com/oasdiff/oasdiff.git", branch: "main"

  # Livecheck against GitHub latest releases is necessary because there was a v1.6.0 release after v2.1.2.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9abd869811277566b2d1c6a6974e0a59488e9809b62623e993810e15bda947df"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e1066b0393dc6fe4ab77bd577afecfff6114642f3e890facc7a12588e851a89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e1066b0393dc6fe4ab77bd577afecfff6114642f3e890facc7a12588e851a89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5e1066b0393dc6fe4ab77bd577afecfff6114642f3e890facc7a12588e851a89"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b7f24077dadbd7818f031c92a839ff2b611dc8b0ffa944ec410d6077eb84d311"
    sha256 cellar: :any,                 x86_64_linux:      "c6cc7680c8246f8db49f1a824b482358b33bc1aa071068e27d49d7fe68c64630"
  end

  depends_on "go" => :build

  resource "homebrew-openapi-test1.yaml", :test do
    url "https://raw.githubusercontent.com/oasdiff/oasdiff/8fdb99634d0f7f827810ee1ba7b23aa4ada8b124/data/openapi-test1.yaml"
    sha256 "f98cd3dc42c7d7a61c1056fa5a1bd3419b776758546cf932b03324c6c1878818"
  end

  resource "homebrew-openapi-test5.yaml", :test do
    url "https://raw.githubusercontent.com/oasdiff/oasdiff/8fdb99634d0f7f827810ee1ba7b23aa4ada8b124/data/openapi-test5.yaml"
    sha256 "07e872b876df5afdc1933c2eca9ee18262aeab941dc5222c0ae58363d9eec567"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/oasdiff/oasdiff/build.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"oasdiff", shell_parameter_format: :cobra)
  end

  test do
    testpath.install resource("homebrew-openapi-test1.yaml")
    testpath.install resource("homebrew-openapi-test5.yaml")

    expected = "[api-path-removed-without-deprecation]"
    assert_match expected, shell_output("#{bin}/oasdiff changelog openapi-test1.yaml openapi-test5.yaml")

    assert_match version.to_s, shell_output("#{bin}/oasdiff --version")
  end
end
