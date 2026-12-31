class Oasdiff < Formula
  desc "OpenAPI Diff and Breaking Changes"
  homepage "https://www.oasdiff.com/"
  url "https://github.com/oasdiff/oasdiff/archive/refs/tags/v1.47.0.tar.gz"
  sha256 "4a0bb0b992c9e3bd77948d505d9fbfdac9368aacf2a836f9d6098aa1b4cdab58"
  license "Apache-2.0"
  head "https://github.com/oasdiff/oasdiff.git", branch: "main"

  # Livecheck against GitHub latest releases is necessary because there was a v1.6.0 release after v2.1.2.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "15917d9193e5910a50b935d3607fc5af4019ca4b9a1791fb42342bf080e6532e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9acb433a893ffcbc774723647a77ac374b938c815e54dc2dfe4978b2ec3af12"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c9acb433a893ffcbc774723647a77ac374b938c815e54dc2dfe4978b2ec3af12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c9acb433a893ffcbc774723647a77ac374b938c815e54dc2dfe4978b2ec3af12"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e937b317d4d9ee21308341f3fe6988f50f5c87d1cccf081f0111ebd343e8202"
    sha256 cellar: :any,                 x86_64_linux:      "5a24d2635ccf3364f8095effe206aa87e9b5c1a0f2a6036f23609d4cd9488850"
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
