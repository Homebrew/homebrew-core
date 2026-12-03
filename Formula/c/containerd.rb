class Containerd < Formula
  desc "Open and reliable container runtime"
  homepage "https://containerd.io"
  url "https://github.com/containerd/containerd/archive/refs/tags/v2.4.3.tar.gz"
  sha256 "8358a8a09b482f86dd16398503ec76841bb8ea9bc6facc3322d83a55fbd6dac4"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "e7d560835eaaf8c0228fa2c37167abb192be8d990347bee5ebd71d5c6c19be3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "472a8189b78e2c49380955c687145595c4b5d92bbde20529ae794526c89b5f31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d508bc74a76d8739d9bb9b4d6cfe04399d2e77c62c266beaa0f3b8e3669fd85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72bbdf6d8b27dd8dce5b3bd556e11961ff1a78655796b6297f504499b3a67d6b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca9230db970d5669c3e7fe959be253a41c0dbd94f1e1ae4fd8e439271debd2db"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d218742d30f9d3218099fc24446fc9aabb670cf5e3bb919e8c9e751a15b81644"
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
