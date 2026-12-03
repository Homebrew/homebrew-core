class OpeniothubServer < Formula
  desc "Server for OpenIoTHub"
  homepage "https://github.com/OpenIoTHub/server-go"
  url "https://github.com/OpenIoTHub/server-go.git",
      tag:      "v1.2.26",
      revision: "0bd215fbb7df3c4eede33db1463323651fb096d1"
  license "MIT"
  head "https://github.com/OpenIoTHub/server-go.git", branch: "master"

  bottle do
    manifest_sha256 "defc64bfbba1bd21743fa9e1ee8b3c2ce6b5fe510bb7669f9a3b2aac37e96867"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3b9868b8279e1a47c330612620d29e47fe30edb140df3d4afdfe405a117c26d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3b9868b8279e1a47c330612620d29e47fe30edb140df3d4afdfe405a117c26d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a3b9868b8279e1a47c330612620d29e47fe30edb140df3d4afdfe405a117c26d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b8377f62153f5de17a7721c9dcbebb54711bcc3e9517273c62e213a9365c21dc"
    sha256 cellar: :any,                 x86_64_linux:      "d4f42c83557f2272c715ba0e19d97378d5c53efa882b551f116c7d5d77845573"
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
