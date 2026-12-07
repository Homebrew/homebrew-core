class Ipapatch < Formula
  desc "CLI tool to patch iOS IPA files and their plugins"
  homepage "https://github.com/asdfzxcvbn/ipapatch"
  url "https://github.com/asdfzxcvbn/ipapatch/archive/refs/tags/v2.1.4.tar.gz"
  sha256 "027ff6ebfdb14db7f7a3dc62eef01b15265ad9655c1f41bd1f9c027a166434b4"
  license "MIT"
  head "https://github.com/asdfzxcvbn/ipapatch.git", branch: "main"

  bottle do
    manifest_sha256 "71b9967d9dbd2b15df8a12fa5ea49d150018a1e230e1e0465f83a65bcad45090"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21c67d0ddac49b50b044b7c45fa2d29bea4cc4e8b476e7b113337b32ea757635"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3c0be6f7d32daea25cfe18624e6d21af003a9a29fc636d1e695f5223729e46c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f3aa4662c13a7eb68c667d5b4872e5ada584afda7623d30e3ade74f7812f4181"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db0f8c737a116ac750499b5d11633bf3821a407634d89cd4c49a566598620242"
    sha256 cellar: :any,                 x86_64_linux:      "838016ac146e6c282ec27340a05b96d3de405a97b8e9be8f65208f4170011f4b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    (testpath/"fake.ipa").write "not a real ipa"
    output = shell_output("#{bin}/ipapatch --input #{testpath}/fake.ipa --inplace --noconfirm 2>&1", 1)
    assert_match "not a valid zip file", output
  end
end
