class Appwrite < Formula
  desc "Command-line tool for Appwrite"
  homepage "https://appwrite.io"
  url "https://github.com/appwrite/sdk-for-cli/archive/refs/tags/29.0.2.tar.gz"
  sha256 "431bd52ed88c5f8073999386e6839471a58094ec1235bf75efc6aa547f13ea3d"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "c31ead9b9765ed9b68456f0c62ee9666696a36f86ea5e7579cc9d8310f121cea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2df4ebf65acea873e8cbef34a85c57deec669bc196760cd7753fb76e5eaa5043"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2df4ebf65acea873e8cbef34a85c57deec669bc196760cd7753fb76e5eaa5043"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2df4ebf65acea873e8cbef34a85c57deec669bc196760cd7753fb76e5eaa5043"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52b2408fd4290ea1aaee47d90044c4ff0d65520ec5a8b8a76d75e5c40793739b"
    sha256 cellar: :any,                 x86_64_linux:      "a9f5176721daafd3f1aec3ec204de6fe62d617c9f7c3d9162d427b3109dd7ee3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    # `go mod tidy` needs module metadata beyond what `go mod download` fetches
    system "go", "mod", "tidy"
  end

  def install
    # https://github.com/appwrite/sdk-for-cli/blob/4399a3321898f40cf982acbd4859d506c9d4d9f4/.goreleaser.yaml#L19-L22
    system "go", "mod", "tidy"
    system "go", "build", *std_go_args(ldflags: "-X github.com/appwrite/sdk-for-cli/internal/app.Version=#{version}")

    generate_completions_from_executable(bin/"appwrite", "completion")
  end

  test do
    output = shell_output("#{bin}/appwrite client --endpoint http://localhost/v1 2>&1", 1)
    assert_match "Error: invalid endpoint", output

    assert_match version.to_s, shell_output("#{bin}/appwrite --version")
  end
end
