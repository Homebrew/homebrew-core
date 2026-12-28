class Librefang < Formula
  desc "Self-hostable operating system for autonomous AI agents"
  homepage "https://librefang.ai"
  url "https://github.com/librefang/librefang/archive/refs/tags/v2026.12.18.tar.gz"
  sha256 "3c7d0045972d43a8517320d6d2b88a59f3550a7fdade7f114b440a7474baa081"
  license "MIT"
  head "https://github.com/librefang/librefang.git", branch: "main"

  bottle do
    manifest_sha256 "9eb9cf77903838335845ce6c1eb8ee1d85e7dee0dad2f90a9d4e78b051391c15"
    sha256 cellar: :any, arm64_golden_gate: "fbf30c799a0932b001e168e127584d28b76cc4294f886d8f4396b850e27b3ada"
    sha256 cellar: :any, arm64_tahoe:       "2452709407450c905fddce095d841bc3da1221076c5f31569471121df5b3a1eb"
    sha256 cellar: :any, arm64_sequoia:     "4a70d25f1c395e0f73ae6ac42018b6722b3e8818de080c9ecb20d88a4f4e3354"
    sha256 cellar: :any, arm64_linux:       "b4afc88b2a441fe160884c77f817253af163e2a6820101d4adcfec34b7ade463"
    sha256 cellar: :any, x86_64_linux:      "3b1efbc1c29e82f3d60fbffce3cc4432c5e89edea05ac67e9bcab8ed5fdcf766"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Fat LTO exceeds the memory available on hosted Linux ARM64 builders.
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin" if github_arm64_linux
    ENV.deparallelize if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"]
    system "cargo", "install", *std_cargo_args(path: "crates/librefang-cli")
  end

  test do
    system bin/"librefang", "init", "--quick"
    assert_path_exists testpath/".librefang/config.toml"
  end
end
