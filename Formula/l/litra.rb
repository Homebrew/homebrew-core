class Litra < Formula
  desc "Control Logitech Litra lights from the command-line"
  homepage "https://github.com/timrogers/litra-rs"
  url "https://github.com/timrogers/litra-rs/archive/refs/tags/v3.4.1.tar.gz"
  sha256 "5cd85d73b42d6304f3697396257051964d63ce460751dd731b98f942363907b8"
  license "MIT"
  head "https://github.com/timrogers/litra-rs.git", branch: "main"

  bottle do
    manifest_sha256 "082002f2b27db067cb26477ae975774bfe302cc2edd6e1afcfc48700523266fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0fd95052c71083983a27e9e9ba5a983535eac1126deab6754d88eb6fb6cc5051"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "554c66d40fe8379fedcf19a246a03bf71fb371e0700d960047c9c2b381295e60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "71fa7b42fa2494ab3867100883304790cf132a4bf4a85fdb45d01f19f8dae992"
    sha256 cellar: :any,                 arm64_linux:       "1ef3087e7ea89cfe0aa1dbc3c8334282520d6d1aee337bb03a557f27bc5235bb"
    sha256 cellar: :any,                 x86_64_linux:      "25d7b9e0e60f1d8770b6edf6fd608ccaebfc5d3a2bb1e2251e64263b021f880f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "hidapi"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Update to use system hidapi for linux build, upstream pr, https://github.com/timrogers/litra-rs/pull/210
    if OS.linux?
      inreplace "Cargo.toml",
                /^(\s*hidapi\s*=\s*)"([^"]+)"\s*$/,
                '\1{ version = "\2", default-features = false, features = ["linux-shared-hidraw"] }'
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/litra --version")
    assert_match "No Logitech Litra devices found", shell_output("#{bin}/litra devices")
  end
end
