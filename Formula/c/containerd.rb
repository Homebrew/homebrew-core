class Containerd < Formula
  desc "Open and reliable container runtime"
  homepage "https://containerd.io"
  url "https://github.com/containerd/containerd/archive/refs/tags/v2.4.4.tar.gz"
  sha256 "2b0627201f26aae996f7b38497be1b1468b15f686a1222be3fd9f6cf1e7fe4f0"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "f9a2bc7627eb0a3d55f43f8df5e1e8bf24106037fa14666a9fc8ea9ca7c5ce72"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a60d0930a0dca17d9749ebd8de8d8313020247cafb3f82ca9ec2106d061e5b0c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecefde37f15fffdacd0e51fb5cb96bfe39b17a64ed66eef8f2d01ecaa914605b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c272864a3cda5dcf87ff015cdba001fd0b5edbce55e9664841da7b2ee3222301"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7557ef1724eeedb33c7e6069875dc5f0ccbfb3ac0b1f65eb1e1523fcda004a52"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ca452bcd3ad0d1d6a183a4de5527160edaf8d90094d7b6b4738916614cef01f9"
  end

  depends_on "go" => :build
  depends_on "go-md2man" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    args =["PREFIX=#{prefix}", "VERSION=#{version}", "REVISION="]
    # STATIC=1 is a workaround for the segfault issue on the Linux arm64 CI.
    # Not locally reproducible.
    # https://github.com/Homebrew/homebrew-core/pull/269867#issuecomment-3977167831
    args << "STATIC=1" if OS.linux?
    system "make", *args
    system "make", "install", "install-doc", "install-man", *args
  end

  def caveats
    caveats = ""
    on_linux do
      caveats = <<~EOS
        For most workloads you need to execute the following command to install OCI and CNI:
          brew install runc cni-plugins

        To run containerd as the current user, execute the following commands:
          brew install nerdctl rootlesskit slirp4netns
          containerd-rootless-setuptool.sh install

        To run containerd as the root user, use `brew services` with `sudo --preserve-env=HOME`.
      EOS
    end
    on_macos do
      caveats = <<~EOS
        The macOS version of containerd does not natively support running containers.
        You need to install an additional runtime plugin such as nerdbox (not packaged in Homebrew yet)
        to run containers on this build of containerd.

        To run the Linux native version of containerd in Linux Machine (Lima), execute the following commands:
          brew install lima
          limactl start
      EOS
    end
    caveats
  end

  service do
    run opt_bin/"containerd"
    # See the caveats for rootless mode
    require_root true
  end

  test do
    assert_match "/run/containerd/containerd.sock: no such file or directory",
      shell_output("#{opt_bin}/ctr info 2>&1", 1)
  end
end
