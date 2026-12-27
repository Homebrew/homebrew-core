class Ludusavi < Formula
  desc "Backup tool for PC game saves"
  homepage "https://github.com/mtkennerly/ludusavi"
  url "https://github.com/mtkennerly/ludusavi/archive/refs/tags/v0.32.1.tar.gz"
  sha256 "187530a3f132c306abb7e0d039c871a30ba71590f1d7357edcc95788d36b1d4e"
  license "MIT"

  bottle do
    manifest_sha256 "c302192a72ab8cd21ed654202298df97f71d20857535c04e5cac1badabf38eae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83acf146e98d143a5dc45bb4d4f934e85a499b3baff2517511d35f49674b30d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a355892c0222b59941927d99cccded90ba1d7bb81fa34c8276391015571e1e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf60e614d98a251625f803eb8b94370a7193032a5332ed9016e67c510eb491b5"
    sha256 cellar: :any,                 arm64_linux:       "9e2befa5465dc096fee01597eb721d6fd115e8e4d6c69e3e95e5f54140352ef8"
    sha256 cellar: :any,                 x86_64_linux:      "9b5461297401e1e8a236a7b136b8f9c1f1755166648ccc4989a507e287e89e1f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "glib"
    depends_on "gtk+3"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ludusavi -V")
    assert_empty shell_output("#{bin}/ludusavi backups").strip
  end
end
