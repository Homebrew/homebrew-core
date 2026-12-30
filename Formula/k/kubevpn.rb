class Kubevpn < Formula
  desc "Offers a Cloud-Native Dev Environment that connects to your K8s cluster network"
  homepage "https://www.kubevpn.dev"
  url "https://github.com/kubenetworks/kubevpn/archive/refs/tags/v2.14.2.tar.gz"
  sha256 "51f31c9ca08ac477bd78574e90871bd918239293aa7eacf51ec6fc1064b18a2e"
  license "MIT"
  head "https://github.com/kubenetworks/kubevpn.git", branch: "master"

  bottle do
    manifest_sha256 "4046905274693d0e977b676d74eac3175bbce1c0f7218f4f4469ab616d341860"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9fd5169b8cbf73cef7c47ac0252c657853e18c13529ffd3c62940df6e0186bf6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "41f6b47184a854fc67746567deaf95368739cc1bb6f52c47504ba1bf9a1fafe9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a01acdc59170faee6f73454f0185b4c9ebfa1d6ae1cff8a944eebd0a0f22c4be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3bac1409200a1ce667748017584498ee3e8653bb910985c2271d1c9f092407bf"
    sha256 cellar: :any,                 x86_64_linux:      "9e087190a37830cbb93c3393b4f62916364e9411793cba6ccc748d26e38c190d"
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
