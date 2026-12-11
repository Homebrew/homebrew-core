class BitwardenCli < Formula
  desc "Secure and free password manager for all of your devices"
  homepage "https://bitwarden.com/"
  url "https://github.com/bitwarden/clients/archive/refs/tags/cli-v2026.11.2.tar.gz"
  sha256 "2c45e1a680799c227ee742c833670c3dbaa1dc637cd3d928d56447d67fdcba78"
  license "GPL-3.0-only"
  head "https://github.com/bitwarden/clients.git", branch: "main"

  livecheck do
    url :stable
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "46c7e6224a81de2ff1c39ea8d846d9bb517bf3fd5a69080a780c2689ef033f0a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56a3e5a5e43a1f4a38e7ebef4f0ae609cf8d02b83daaf53ab799bdc5cdada711"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56a3e5a5e43a1f4a38e7ebef4f0ae609cf8d02b83daaf53ab799bdc5cdada711"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b1e370507b26cabd2a55a7e2ab9f8f43a426e8eb6087b538a23c86f6cf83678"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56a3e5a5e43a1f4a38e7ebef4f0ae609cf8d02b83daaf53ab799bdc5cdada711"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "56a3e5a5e43a1f4a38e7ebef4f0ae609cf8d02b83daaf53ab799bdc5cdada711"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args(prefix: false)
    cd buildpath/"apps/cli" do
      # The `oss` build of Bitwarden is a GPL backed build
      system "npm", "run", "build:oss:prod", "--ignore-scripts"
      system "npm", "install", *std_npm_args
    end
    bin.install_symlink libexec.glob("bin/*")

    generate_completions_from_executable(bin/"bw", "completion", "--shell", shells: [:zsh])
  end

  test do
    assert_equal 10, shell_output("#{bin}/bw generate --length 10").length

    output = pipe_output("#{bin}/bw encode", "Testing", 0)
    assert_equal "VGVzdGluZw==", output
  end
end
