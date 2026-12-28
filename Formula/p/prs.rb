class Prs < Formula
  desc "Secure, fast & convenient password manager CLI with GPG & git sync"
  homepage "https://timvisee.com/projects/prs"
  url "https://github.com/timvisee/prs/archive/refs/tags/v0.5.10.tar.gz"
  sha256 "76115774064337a407ff4bf522e06e7fa7047b631134e88ffebccb702edbc657"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "f18f50127f1634e20f09ad1d7b53c127fc31a12cdd15748c5f0f1d2d32a44fa8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d52dcfb3fdbfdb52de0b26f1348d78ff8decf7b89fafd9516880e8b2996d643"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d683d45b48888899ab499b4bc37f6bf7632f4a67e8f4a325496633f1208befc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56c5e7cd084d87c09d0f235cb23b5e4ced08b4590c6739ae90f108a3ef2822fe"
    sha256 cellar: :any,                 arm64_linux:       "e730611af0c9999fd3d847e2459e059458b630e0c864166d7f6fc0b545eb09f7"
    sha256 cellar: :any,                 x86_64_linux:      "ed363ee593e0c979e81f62ef9603a5e439789db499a90c5ac421b80f85a0dc55"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gnupg"

  on_linux do
    depends_on "libxcb"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")

    generate_completions_from_executable(bin/"prs", "internal", "completions")
  end

  test do
    ENV["PASSWORD_STORE_DIR"] = testpath/".store"

    assert_match "prs recipients generate", shell_output("#{bin}/prs init --no-interactive 2>&1")
    assert_match version.to_s, shell_output("#{bin}/prs --version")
    assert_empty shell_output("#{bin}/prs list --no-interactive --quiet")
  end
end
