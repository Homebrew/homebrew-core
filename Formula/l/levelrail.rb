class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.7.7.tar.gz"
  sha256 "962d3d6979dc2448f5e2d62df95efcd5db1d8599d20994918ffb30deb99add3d"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "38009cf3de43eb87ad7291bf18e3a82067375e4cb51733a5857ad07cd9bfb947"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0bb9c9de22de7c7c48fdc70a81e3ea96987973582aacea71efab401d5ab312e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0bb9c9de22de7c7c48fdc70a81e3ea96987973582aacea71efab401d5ab312e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0bb9c9de22de7c7c48fdc70a81e3ea96987973582aacea71efab401d5ab312e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a4d230330b39a65139da8c6983d1e3a421af77abdad749f3dab33c3e7b8a1c2c"
    sha256 cellar: :any,                 x86_64_linux:      "59098550dfc6f096852b6f6ad33a06c153df9a30fcaf6e8d40cda9a868cbf061"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/glincker/levelrail/internal/version.Version=v#{version}"
    system "go", "build", *std_go_args(output: bin/"levelrail-cli", ldflags:), "./cmd/levelrail-cli"
    generate_completions_from_executable(bin/"levelrail-cli", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/levelrail-cli version")

    (testpath/"compose.yaml").write <<~YAML
      services:
        web:
          image: nginx:alpine
          ports:
            - "8080:80"
    YAML

    output = shell_output("#{bin}/levelrail-cli apps validate --file #{testpath}/compose.yaml --json")
    assert_match "\"format\": \"compose\"", output
    assert_match "\"services\": 1", output
  end
end
