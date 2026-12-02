class HfMount < Formula
  desc "Mount Hugging Face Buckets and repos as local filesystems"
  homepage "https://github.com/huggingface/hf-mount"
  url "https://github.com/huggingface/hf-mount/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "2e1a09d4f060ad87512fcfb4f69417cb74f91deabdd5a3c90423266bd5eec2c1"
  license "Apache-2.0"
  head "https://github.com/huggingface/hf-mount.git", branch: "main"

  bottle do
    manifest_sha256 "02551d74bc43f469f7648205d4ae2acfdd9f1a92e484def8d5a4c981ac084033"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d119403940977a3662f1e96b159cc6ec28b43246d0cdf02e266eff5806463152"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be76288a33497d61142b3495cd532535a3aa6dc707b9efcad2f61642c3c22e6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8bedda2f3614f84cea8f84f5c993c8bb7576d9bef2f5ecd6e53901c866edbb31"
    sha256 cellar: :any,                 arm64_linux:       "b207b965addc242acd7887214594b7214ab3a36bcee1bf7d32c9712cf5263e23"
    sha256 cellar: :any,                 x86_64_linux:      "1cb2ab522743658f8e409ad71629e99e65491806d55deb6b5ad2f8249102e23d"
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
