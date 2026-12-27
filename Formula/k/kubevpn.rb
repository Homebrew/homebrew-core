class Kubevpn < Formula
  desc "Offers a Cloud-Native Dev Environment that connects to your K8s cluster network"
  homepage "https://www.kubevpn.dev"
  url "https://github.com/kubenetworks/kubevpn/archive/refs/tags/v2.14.1.tar.gz"
  sha256 "78f8942e080a63cf9aaaa8756b125b858f48b692178266acc8bfb3466642860e"
  license "MIT"
  head "https://github.com/kubenetworks/kubevpn.git", branch: "master"

  bottle do
    manifest_sha256 "ecfbba463efc88da299645a2546e14fcef8dbb8f9d7a46b7e1f7577fdf6beb9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da85dadfce670a19217b369dbfbecc72c548b41ead88ba4847a55333613e0967"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0067706046ef5ca8df59bf925a45573f79429fe51476e35b2239b7270a12f125"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c2547540e4c840a91ccbf7ba470af8a65137165324ee029b63678d2e5badd7c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2613f738f1298f406e63b8816757dffa41647afce54132cae7d38a0665f63b48"
    sha256 cellar: :any,                 x86_64_linux:      "69df159de78e604c504951ce572e0f24097c2131a88865e9b1c4d32fb1685ecd"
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
