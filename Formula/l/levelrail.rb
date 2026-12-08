class Levelrail < Formula
  desc "Command-line client for the Levelrail self-hosted deployment platform"
  homepage "https://levelrail.com"
  url "https://github.com/glincker/levelrail/archive/refs/tags/v1.6.2.tar.gz"
  sha256 "636ad44cb0db84be578645659db72cff5fba5f5f4845cd5405f2bfe9efae5af9"
  license "Apache-2.0"
  head "https://github.com/glincker/levelrail.git", branch: "main"

  bottle do
    manifest_sha256 "b521bc28b11952224e138539aade4fb2111ea736188695f7f9f249051780b3c2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "61c9486023920187b4530fd2d32b47f880258b84556269ae1f9b6c5ecc519d09"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61c9486023920187b4530fd2d32b47f880258b84556269ae1f9b6c5ecc519d09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61c9486023920187b4530fd2d32b47f880258b84556269ae1f9b6c5ecc519d09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ce2a460fc52ffd0fa4ca366711820e9cea7c50d8b1c510ebe531cc5c351620a4"
    sha256 cellar: :any,                 x86_64_linux:      "3bdd8febfc06ebf4a5ee28ffcf045549442a3d8839028d649ddae7c78eb76f88"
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
