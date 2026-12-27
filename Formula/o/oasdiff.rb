class Oasdiff < Formula
  desc "OpenAPI Diff and Breaking Changes"
  homepage "https://www.oasdiff.com/"
  url "https://github.com/oasdiff/oasdiff/archive/refs/tags/v1.46.0.tar.gz"
  sha256 "2fc28f728da8984cad4deb89d0a7a153417f99afa18db11cbd5c77342dacf46b"
  license "Apache-2.0"
  head "https://github.com/oasdiff/oasdiff.git", branch: "main"

  # Livecheck against GitHub latest releases is necessary because there was a v1.6.0 release after v2.1.2.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0045971fbfddd60b3b175db496bd42ab38764b6d0810d5c5eb4990d23248feaf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aea7fc74ad126138a2baa9a161f1e3bb3c3aac9dba6e534cd14ca0ee61b02c2e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aea7fc74ad126138a2baa9a161f1e3bb3c3aac9dba6e534cd14ca0ee61b02c2e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aea7fc74ad126138a2baa9a161f1e3bb3c3aac9dba6e534cd14ca0ee61b02c2e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c7979ec79f992d64a8453b5610433ed8138376f7ca816b95c948b12016c65702"
    sha256 cellar: :any,                 x86_64_linux:      "c974f6776641d3d25ff5525e48dfcf874eb50aa8616aa1048ab44ad452081557"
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
