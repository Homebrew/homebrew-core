class OpeniothubServer < Formula
  desc "Server for OpenIoTHub"
  homepage "https://github.com/OpenIoTHub/server-go"
  url "https://github.com/OpenIoTHub/server-go.git",
      tag:      "v1.2.27",
      revision: "231fab00c6bf9013a35fd15c5537ac961a1025e0"
  license "MIT"
  head "https://github.com/OpenIoTHub/server-go.git", branch: "master"

  bottle do
    manifest_sha256 "984265693c7a162391cd54d000dea8f142c01a0da1cb118318a79b8497b097b1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e47441f3cb90460b70a34e90678fdd4192d02037db2604e16e90d84da6394881"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e47441f3cb90460b70a34e90678fdd4192d02037db2604e16e90d84da6394881"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e47441f3cb90460b70a34e90678fdd4192d02037db2604e16e90d84da6394881"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a4589f1c0680f220f22ce49612c2ed474ebe0099b0b703ced40451249d93494f"
    sha256 cellar: :any,                 x86_64_linux:      "0fa9045a11a961d62b093a86ee39b6d09bfe1e7e90575d0c8dc2dfa834272a48"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    (etc/"server-go").mkpath
    system "go", "build", "-mod=vendor", *std_go_args(ldflags: :goreleaser)
    bin.install_symlink bin/"openiothub-server" => "server-go"
    etc.install "server-go.yaml" => "server-go/server-go.yaml"
  end

  service do
    run [opt_bin/"openiothub-server", "-c", etc/"server-go.yaml"]
    keep_alive true
    log_path var/"log/openiothub-server.log"
    error_log_path var/"log/openiothub-server.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/openiothub-server -v 2>&1")
    assert_match "config created", shell_output("#{bin}/openiothub-server init --config=server.yml 2>&1")
    assert_path_exists testpath/"server.yml"
  end
end
