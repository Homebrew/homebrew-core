class Oasdiff < Formula
  desc "OpenAPI Diff and Breaking Changes"
  homepage "https://www.oasdiff.com/"
  url "https://github.com/oasdiff/oasdiff/archive/refs/tags/v1.44.0.tar.gz"
  sha256 "f626a997e86c74a0065b813b7e7caea7b406ce71145b004660feecfb11eec1ce"
  license "Apache-2.0"
  head "https://github.com/oasdiff/oasdiff.git", branch: "main"

  # Livecheck against GitHub latest releases is necessary because there was a v1.6.0 release after v2.1.2.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "512209cae11f0177196b3692462e9958aecbf53cec3f59fd88a4cb2bdb9d7a1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de9c26c603e30652c42e5d4f6c200859405fcd37463eab72983fff1f84fa8b04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de9c26c603e30652c42e5d4f6c200859405fcd37463eab72983fff1f84fa8b04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "de9c26c603e30652c42e5d4f6c200859405fcd37463eab72983fff1f84fa8b04"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79666997d076548ae6c151a4f52f816550075307fe6b8c6dc36838c06c5f625e"
    sha256 cellar: :any,                 x86_64_linux:      "746bf05975b27716da42c72eda609399ae6e206ddb4673f2f2723e067677e330"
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
