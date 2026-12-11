class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.80.5.tar.gz"
  sha256 "a4a2d2bcdfd7a92663069e7df675febedce361d343852577e2aab952ff00ffa7"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "7fd3320ff2e97cb3f221c6c1167bc7c1dbd88f4aedf12776a9608c20613f0007"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4af427f14cf7d17ce880e18b3661d69ffca9fd351a56d95c5b5f1d798bd8508"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f0e55dad5c74658b7b077152ee17a5c339319439082e71b818a42294c65fcf3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8e81f6f5db8061351e15d822f54ff1f70151c057fa6a7c1ca0da1a98edc7a23"
    sha256 cellar: :any,                 arm64_linux:       "5ffa5062f0cfb79f2e15d11e390d98807bd4fe68805c4c09ae44d1f5885ce186"
    sha256 cellar: :any,                 x86_64_linux:      "1dedb6fef05b1a69aaad02892d952146f7ee2adf8b96ab0cbcd088e701bd9ace"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
