class TrzszSsh < Formula
  desc "Highly OpenSSH-compatible client with extended features"
  homepage "https://trzsz.github.io/tssh"
  url "https://github.com/trzsz/trzsz-ssh/archive/refs/tags/v0.1.30.tar.gz"
  sha256 "4304a0a3614b746690fdd2d33caff79d15729faf7fcf6c806680fd7e83f038be"
  license "MIT"

  bottle do
    manifest_sha256 "3b03241f9195071210c9dc66e837691861d0c85b0f9634f4de3b2db6781d06c2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc97e3c40fc5e0c057d273212b8af1c524c731502e1a6d43c49e8855e1711179"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc97e3c40fc5e0c057d273212b8af1c524c731502e1a6d43c49e8855e1711179"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dc97e3c40fc5e0c057d273212b8af1c524c731502e1a6d43c49e8855e1711179"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "154752f8f968d91c96c025a0216638a7c8c4d8a2eff4616bb8419dd2cc47932c"
    sha256 cellar: :any,                 x86_64_linux:      "5a5a4be4a3fcf771439d3f3f598e9ca29b34a8f83d48c72dca48d3820c878188"
  end

  depends_on "go" => :build

  conflicts_with "tssh", because: "both install `tssh` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"tssh"), "./cmd/tssh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tssh -v")

    assert_match "invalid option", shell_output("#{bin}/tssh -o abc 2>&1", 11)
    assert_match "invalid bind specification", shell_output("#{bin}/tssh -D xyz 2>&1", 11)
    assert_match "invalid forwarding specification", shell_output("#{bin}/tssh -L 123 2>&1", 11)
  end
end
