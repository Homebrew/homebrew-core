class NovaFairwinds < Formula
  desc "Find outdated or deprecated Helm charts running in your cluster"
  homepage "https://github.com/FairwindsOps/nova"
  url "https://github.com/FairwindsOps/nova/archive/refs/tags/v3.12.5.tar.gz"
  sha256 "f36deefe22a9bb44a7cfe1dbdaed77c9f9441beb18b5e8ef49eabf5655b39a99"
  license "Apache-2.0"
  head "https://github.com/FairwindsOps/nova.git", branch: "master"

  bottle do
    manifest_sha256 "ed90b0b83b6628d06401f812058451172729ba3e85318028afe7216d870f5ef1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "425f5ee7c08948b492fb89106d37ccb86641c2066868c1d1ee790215b1d00217"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "425f5ee7c08948b492fb89106d37ccb86641c2066868c1d1ee790215b1d00217"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "425f5ee7c08948b492fb89106d37ccb86641c2066868c1d1ee790215b1d00217"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "888633ae2dc92b66dc38d5d2596b855976d3d8ec73b0bb47f94c86e39b6ecb80"
    sha256 cellar: :any,                 x86_64_linux:      "72711e71dfd9cef6f16450d6ef7b2cee99db35fd742c32f00198ba97f69cfa08"
  end

  depends_on "go" => :build

  conflicts_with "open-simh", because: "both install `nova` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.commit=#{tap.user}"
    system "go", "build", *std_go_args(output: bin/"nova", ldflags:)

    generate_completions_from_executable(bin/"nova", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nova version")

    system bin/"nova", "generate-config", "--config=nova.yaml"
    assert_match "chart-ignore-list: []", (testpath/"nova.yaml").read

    output = shell_output("#{bin}/nova find --helm 2>&1", 255)
    assert_match "try setting KUBERNETES_MASTER environment variable", output
  end
end
