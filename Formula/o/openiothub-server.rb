class OpeniothubServer < Formula
  desc "Server for OpenIoTHub"
  homepage "https://github.com/OpenIoTHub/server-go"
  url "https://github.com/OpenIoTHub/server-go.git",
      tag:      "v1.2.28",
      revision: "b07f02e588f78182f2a433a08970f6f8d99a42d8"
  license "MIT"
  head "https://github.com/OpenIoTHub/server-go.git", branch: "master"

  bottle do
    manifest_sha256 "d452b3038a4a1267a2ce6f75fb217d7ef1196d1de62a9388a29cf70e795b0941"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cf660a48acd90613c6af0f35e50492b7ba12ec845fefcea907288363524a814e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf660a48acd90613c6af0f35e50492b7ba12ec845fefcea907288363524a814e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf660a48acd90613c6af0f35e50492b7ba12ec845fefcea907288363524a814e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e8a537a42403b7235b925104951e284ee3ea63056d660bc5ba6c0e4c2f07353"
    sha256 cellar: :any,                 x86_64_linux:      "404eb429fd432e654a9061b4dad1a1ae20487551b2f8cf7649a793d95ecce5a0"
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
