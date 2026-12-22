class Kubevpn < Formula
  desc "Offers a Cloud-Native Dev Environment that connects to your K8s cluster network"
  homepage "https://www.kubevpn.dev"
  url "https://github.com/kubenetworks/kubevpn/archive/refs/tags/v2.14.0.tar.gz"
  sha256 "624553dd4599fb7b78e19d7c82fd6fa970c7b96fb15668418a217fef19364ad7"
  license "MIT"
  head "https://github.com/kubenetworks/kubevpn.git", branch: "master"

  bottle do
    manifest_sha256 "9468fb268d2db0572c72d33027e7ff96c236784732d6fc829bf2bb4538100fe9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66eb6e3a3208bf2a3939d9a397c0101eb455181aa87aab10afe7e41cfceac7f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60ef263c5234dfe2143371c7ea959d7433fc595115c11f693d25a477d1dc825c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bd77be76fcc6bd95b3c635ea89de4f9556c0b573862a77ab95ec8c8d6f55d6ff"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee722c6eee73fe6c0c17bd1c18c4ced404ecaa7212e706b408266cb10840f23c"
    sha256 cellar: :any,                 x86_64_linux:      "26c186e585edcb8ee99c35e527af74e49c47bc59bff83343320feb5960cf5ae6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    goos = Utils.safe_popen_read("#{formula_opt_bin("go")}/go", "env", "GOOS").chomp
    goarch = Utils.safe_popen_read("#{formula_opt_bin("go")}/go", "env", "GOARCH").chomp
    project = "github.com/wencaiwulue/kubevpn/v2"
    ldflags = %W[
      -X #{project}/pkg/config.Image=ghcr.io/kubenetworks/kubevpn:v#{version}
      -X #{project}/pkg/config.Version=v#{version}
      -X #{project}/pkg/config.GitCommit=#{tap.user}
      -X #{project}/cmd/kubevpn/cmds.BuildTime=#{time.iso8601}
      -X #{project}/cmd/kubevpn/cmds.Branch=master
      -X #{project}/cmd/kubevpn/cmds.OsArch=#{goos}/#{goarch}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/kubevpn"

    generate_completions_from_executable(bin/"kubevpn", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubevpn version")
    assert_path_exists testpath/".kubevpn/config.yaml"
    assert_path_exists testpath/".kubevpn/daemon"
  end
end
