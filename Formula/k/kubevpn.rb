class Kubevpn < Formula
  desc "Offers a Cloud-Native Dev Environment that connects to your K8s cluster network"
  homepage "https://www.kubevpn.dev"
  url "https://github.com/kubenetworks/kubevpn/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "b5d1ade78e997821a7a252ac5d9be6969d537f8dd299cc2519913e3fa3a36945"
  license "MIT"
  head "https://github.com/kubenetworks/kubevpn.git", branch: "master"

  bottle do
    manifest_sha256 "73cc3dff8ec8927ca0f51278e54540e929cd02434f9d10ada0a970465bd22295"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82dc697d4edcf3cb2803b224d2c22926bfd0ff26e745acc6c7afd51475508db8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e89221ff214012bdfdb345341564b6785f64619541bf0a220799edb6c3dc50f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af712d135d86bcd3b973d54c78284c0f7b6a93cbf0cf605f274580378ba7dbe4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "16d3653841e96e26b7f491a7149183c121d0978cbe494f60dc8a87593d260774"
    sha256 cellar: :any,                 x86_64_linux:      "87eed99ac61ec979926387b5ae74d74b9f3f12b1d52cb38dd2b102bf373ce058"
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
