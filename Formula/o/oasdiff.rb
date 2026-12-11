class Oasdiff < Formula
  desc "OpenAPI Diff and Breaking Changes"
  homepage "https://www.oasdiff.com/"
  url "https://github.com/oasdiff/oasdiff/archive/refs/tags/v1.43.0.tar.gz"
  sha256 "30936621b9898aecbd133d25ea24ff499ebe1afc6d7359a526eeafd48ff31705"
  license "Apache-2.0"
  head "https://github.com/oasdiff/oasdiff.git", branch: "main"

  # Livecheck against GitHub latest releases is necessary because there was a v1.6.0 release after v2.1.2.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d2cae9bbf13507019038df91950e93d895f02d70c8a366389f6bd574baed05d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cec027e9f022bcc891e8dbf63058c44116813c5d1050e8d5af867f6462d913e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7cec027e9f022bcc891e8dbf63058c44116813c5d1050e8d5af867f6462d913e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cec027e9f022bcc891e8dbf63058c44116813c5d1050e8d5af867f6462d913e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "13697e43c90b00f71ea0f1e70b788f6ee70172ec39b5bd6fc480038a0cb4a8a9"
    sha256 cellar: :any,                 x86_64_linux:      "92e57526188ed732d6b8728470be1a9198487dbd385630d7ff4e77e47d628116"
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
