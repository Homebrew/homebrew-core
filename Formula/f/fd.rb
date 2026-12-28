class Fd < Formula
  desc "Simple, fast and user-friendly alternative to find"
  homepage "https://github.com/sharkdp/fd"
  url "https://github.com/sharkdp/fd/archive/refs/tags/v10.5.2.tar.gz"
  sha256 "8991b6504cac33c00528050622dfe3f2a0db1be1a6faf99f69b46d1a8f737dc5"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/sharkdp/fd.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "43ad4e640b7c188a7cd9edc0ede6c37147cff7f197d0722d2facbc6b1db20fa2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6734f09393b9d176fb30249539158ffb64da12fa5931ac4eb2a66f1887285ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "69f9dca716c226f0f803c45887c3458ad4aecb87ab44e6af3905ef8cab3c046d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "49ab0e32ea8d08da7d558b9bf824ee014bf27c41a08a4483f4957f258d26a1b7"
    sha256 cellar: :any,                 arm64_linux:       "194cd10d31b8be138503b07544133419a4446ae88fa5de219950c1fa930fb73c"
    sha256 cellar: :any,                 x86_64_linux:      "e8665a20395f69dd2c8dd89d17860e56dfd0e69e1a65458be2340268f5381928"
  end

  depends_on "rust" => :build

  conflicts_with "fdclone", because: "both install `fd` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["JEMALLOC_SYS_WITH_LG_PAGE"] = "16" if Hardware::CPU.arm? && OS.linux?
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"fd", "--gen-completions", shells: [:bash, :fish, :pwsh])
    zsh_completion.install "contrib/completion/_fd"
    man1.install "doc/fd.1"
  end

  test do
    touch "foo_file"
    touch "test_file"
    assert_equal "test_file", shell_output("#{bin}/fd test").chomp
  end
end
