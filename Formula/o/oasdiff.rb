class Oasdiff < Formula
  desc "OpenAPI Diff and Breaking Changes"
  homepage "https://www.oasdiff.com/"
  url "https://github.com/oasdiff/oasdiff/archive/refs/tags/v1.42.0.tar.gz"
  sha256 "e0ed6197b3a1d98e64863aadb5b9c27e472c41fd26ac6d1e98d31cead2b990b3"
  license "Apache-2.0"
  head "https://github.com/oasdiff/oasdiff.git", branch: "main"

  # Livecheck against GitHub latest releases is necessary because there was a v1.6.0 release after v2.1.2.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fff4263b993291a0d74a34d5fce1f6c5ae875b9bc25626a1215914cd80170c7e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e85fadde2fded7b81c4a308482fb4ceb88b6a2b4658c81390c87e397c0983796"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e85fadde2fded7b81c4a308482fb4ceb88b6a2b4658c81390c87e397c0983796"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e85fadde2fded7b81c4a308482fb4ceb88b6a2b4658c81390c87e397c0983796"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0663a93ec4f350c1f9aef6cf665fa3bbc8e81242843e11468519c053bb6172a3"
    sha256 cellar: :any,                 x86_64_linux:      "1bf52fcdafe4fdd6c0c02a5da8aa8c6e7c7c998fe2492151d1f1e306e5298ee6"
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
