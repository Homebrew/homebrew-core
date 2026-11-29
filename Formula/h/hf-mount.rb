class HfMount < Formula
  desc "Mount Hugging Face Buckets and repos as local filesystems"
  homepage "https://github.com/huggingface/hf-mount"
  url "https://github.com/huggingface/hf-mount/archive/refs/tags/v0.14.1.tar.gz"
  sha256 "5f3a81d4f2b837061476649b3b103577bd1e550a9da374dde9a44cee0e28287b"
  license "Apache-2.0"
  head "https://github.com/huggingface/hf-mount.git", branch: "main"

  bottle do
    manifest_sha256 "25f901933399c7e9d068a27190dca98f4320df77d598fc480f936a663af0bac6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eaaa1b0baf18d114020f9cebb74368301f63c1ede15fc857440196ac528b3cc8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "891790bafd21ffc57fb3eea61693f8efc05e2c1cebc59a080eb6566d6a351928"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8881636261e05a8dacf4bd81ca4223c14b49868526c80d401fb820de3aa0febf"
    sha256 cellar: :any,                 arm64_linux:       "f3235602358cf723dc63ae41b51479085c627fe4737a0e5ce8c35c7dd8d24b7f"
    sha256 cellar: :any,                 x86_64_linux:      "2b61d68eeabab5642e81207f763e514726802ee520ebdc08a3131aa0c466953c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "libfuse"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # macOS FUSE needs closed-source macFUSE (not allowed in homebrew/core)
    features = ["nfs"]
    bins = ["hf-mount", "hf-mount-nfs"]
    if OS.linux?
      features << "fuse"
      bins << "hf-mount-fuse"
    end

    bins.each do |bin_name|
      system "cargo", "install", "--no-default-features",
             "--bin", bin_name, *std_cargo_args(features:)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hf-mount --version")

    # Daemon registry commands work offline and exercise the PID-file machinery.
    assert_match "No running daemons", shell_output("#{bin}/hf-mount status 2>&1")
    assert_match "no daemon found",
                 shell_output("#{bin}/hf-mount stop #{testpath}/nothing 2>&1", 1)
  end
end
