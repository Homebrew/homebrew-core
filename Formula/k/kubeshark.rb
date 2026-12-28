class Kubeshark < Formula
  desc "API Traffic Analyzer providing real-time visibility into Kubernetes network"
  homepage "https://kubeshark.com"
  url "https://github.com/kubeshark/kubeshark/archive/refs/tags/v53.7.0.tar.gz"
  sha256 "546133e2eb0b0e4063e4f8cc8e30bd62b08f8a4fbd769b24c714e47c0cd54116"
  license "Apache-2.0"
  head "https://github.com/kubeshark/kubeshark.git", branch: "master"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5e0d8d6a8be49b25c075ef2a7b6a6616ed90de584f0521b0f722305881cd7eb2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88681156cd89efee88cd4dfbe4faeffac937ec33e602e6f47e82f5ff85a0b9e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7040043136055b76fca5de1783b6a07ad9e173ae8101315f31cd3a67104c3e1f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "65b1ca8b80a5ddb44c56337e4790b15a69c1da0c2687227bd77c2ead1b49aedb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b5b076c352e410e1119271765a381a1e6858bc8b99c90ce3dada66733cbfa65"
    sha256 cellar: :any,                 x86_64_linux:      "0486a7ef24de77a6256ff7b6b803e62bee3bbe61346b0d23078883914b4cb945"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X "github.com/kubeshark/kubeshark/misc.Platform=#{OS.kernel_name}_#{Hardware::CPU.arch}"
      -X "github.com/kubeshark/kubeshark/misc.BuildTimestamp=#{time}"
      -X "github.com/kubeshark/kubeshark/misc.Ver=v#{version}"
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"kubeshark", shell_parameter_format: :cobra)
  end

  test do
    version_output = shell_output("#{bin}/kubeshark version")
    assert_equal "v#{version}", version_output.strip

    tap_output = shell_output("#{bin}/kubeshark tap 2>&1")
    assert_match ".kube/config: no such file or directory", tap_output
  end
end
