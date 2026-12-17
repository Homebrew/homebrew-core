class Aqua < Formula
  desc "Declarative CLI Version manager"
  homepage "https://aquaproj.github.io/"
  url "https://github.com/aquaproj/aqua/archive/refs/tags/v2.66.2.tar.gz"
  sha256 "437480ff9cfd982849dd5a3d03977a1618d00bd5552422b8cedfe14a28cb6df6"
  license "MIT"
  head "https://github.com/aquaproj/aqua.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "224e18dc6cf0c2087fb2de03ffe8a636f91d571313ec0fe48dc0d7cce9f84424"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a213cf0cde3d5900e8d88ecaa9e46d03afee83e208fd1a76a44610fc8bf11e48"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a213cf0cde3d5900e8d88ecaa9e46d03afee83e208fd1a76a44610fc8bf11e48"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a213cf0cde3d5900e8d88ecaa9e46d03afee83e208fd1a76a44610fc8bf11e48"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0ed2838ad511a365805889b3e7e8f7ee75942454385bd41b6fddb0696ce8b326"
    sha256 cellar: :any,                 x86_64_linux:      "4e15b3b42bc742325444a69372821ee368ce3262359c6b8c87e8888ab9a79ede"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/aqua"

    generate_completions_from_executable(bin/"aqua", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aqua --version")

    system bin/"aqua", "init"
    assert_match "depName=aquaproj/aqua-registry", (testpath/"aqua.yaml").read
  end
end
