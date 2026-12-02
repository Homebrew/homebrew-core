class Rootlesskit < Formula
  desc "Linux-native \"fake root\" for implementing rootless containers"
  homepage "https://github.com/rootless-containers/rootlesskit"
  url "https://github.com/rootless-containers/rootlesskit/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "e6b4c1254b9c7f22fbf81a2ee824b67ba06bd0fef5f1b238f684d6532ba0ee45"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c8c1d80892d9560a0c8639a7667b351fa3a4cdcda3502b26b950c892e22bbec6"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "af5073620e44e0dd083ed6b23d8dcb6d4fc1a6a6c1960b6950d2831dabb0d093"
    sha256 cellar: :any,                 x86_64_linux: "d28f02510402b09f86bb3f9fa6f2991c953b4e78f6dd8735ac3d26f1411d47f7"
  end

  depends_on "go" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/rootlesskit"
    system "go", "build", *std_go_args(output: bin/"rootlessctl"), "./cmd/rootlessctl"
    # cmd/rootlesskit-docker-proxy is not installed here, because it has been deprecated
    # since the feature was merged into Docker v28.
    doc.install Dir["docs/*"]
  end

  def caveats
    <<~EOS
      Depending on the kernel configuration, you may need to add the following line to
      /etc/sysctl.d/99-rootless.conf, and run `sysctl -a`:
        kernel.apparmor_restrict_unprivileged_userns = 0
    EOS
  end

  test do
    assert_match "specify --socket or set $ROOTLESSKIT_STATE_DIR", shell_output("#{bin}/rootlessctl info 2>&1", 1)
  end
end
