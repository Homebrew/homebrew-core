class Arf < Formula
  desc "Modern R console with syntax highlighting and fuzzy search"
  homepage "https://github.com/eitsupi/arf"
  url "https://github.com/eitsupi/arf/archive/refs/tags/v0.7.4.tar.gz"
  sha256 "07ab37d598942d7085635b2edf9d8f2de14c2050b56dee83d59647d0c35cc2d4"
  license "MIT"

  bottle do
    manifest_sha256 "b3a2087b35fa397202c3ea41e1c0b5f17bc0918ed7728b2247fc533932c14af9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27169927f7b8ebd8bb3b0a0d7aa974f672192ef691002e846b2cdd2685487809"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc5ccdbfae552cbb013e275adc06fa7a9c4770151e7db5b658081af05e4d7601"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6267cb2bfedf472aecde92ab7f3bcdf127889fb2ee51e8c870a66b9eda09ef0b"
    sha256 cellar: :any,                 arm64_linux:       "f9d4d710b01fce098d7a6a8558af8e9ce07185b9c3ed058d893036b6a17e880e"
    sha256 cellar: :any,                 x86_64_linux:      "abef457eabea950b6af7daea483799fdd2ae71821a8e4cc29c812065472029bc"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/arf-console")

    generate_completions_from_executable(bin/"arf", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/arf --version")

    system bin/"arf", "config", "init"
    if OS.mac?
      assert_path_exists testpath/"Library/Application Support/arf/arf.toml"
    else
      assert_path_exists testpath/".config/arf/arf.toml"
    end
    system bin/"arf", "config", "check"

    assert_match "history", shell_output("#{bin}/arf history schema")
    assert_match "sessions", shell_output("#{bin}/arf ipc list")
  end
end
