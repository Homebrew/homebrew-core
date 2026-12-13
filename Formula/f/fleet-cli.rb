class FleetCli < Formula
  desc "Manage large fleets of Kubernetes clusters"
  homepage "https://fleet.rancher.io/"
  url "https://github.com/rancher/fleet/archive/refs/tags/v0.17.1.tar.gz"
  sha256 "e748cef4fb71628978923e538ee5ab93095521c3fb1c5ada80bbb1850a94cbab"
  license "Apache-2.0"
  head "https://github.com/rancher/fleet.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ca475fa1a4b5d4367afd9053c62f4b332f64abf0f5446697470ecd9b00668aac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18f123652d7fcf4ea69f1dfb590a1e325421b2077bf9a030436febb931ed6b4a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f97a92c2faa06f7936eb3b11f63cae1515478e3715741a65ab7dbc5685d3733"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64a4693581272ca90a7328029559c8182bfc9b914a8a354086cb3d4ca68fb108"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dbd636a29c6b7e45ad33b7b130ffc16e727afe165b68e94c61ab634d1920d7fe"
    sha256 cellar: :any,                 x86_64_linux:      "ac31ac6d44005d38f8409550bf1badd25a111a993810bb4fdfa01ec0997fb158"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/rancher/fleet/pkg/version.Version=#{version}
      -X github.com/rancher/fleet/pkg/version.GitCommit=#{tap.user}
    ]
    system "go", "build", *std_go_args(output: bin/"fleet", ldflags:), "./cmd/fleetcli"

    generate_completions_from_executable(bin/"fleet", shell_parameter_format: :cobra)
  end

  test do
    system "git", "clone", "https://github.com/rancher/fleet-examples"
    assert_match "kind: Deployment", shell_output("#{bin}/fleet test fleet-examples/simple 2>&1")

    assert_match version.to_s, shell_output("#{bin}/fleet --version")
  end
end
