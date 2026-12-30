class Ryelang < Formula
  desc "Rye is a homoiconic programming language focused on fluid expressions"
  homepage "https://ryelang.org/"
  url "https://github.com/refaktor/rye/archive/refs/tags/v0.2.88.tar.gz"
  sha256 "b3460e97efe06d2a66e873ece98eae224889e7e09764d07d3ef50fc890644e67"
  license "BSD-3-Clause"
  head "https://github.com/refaktor/rye.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7982c0421400d7affe92fc152d6b233b4a79055c7191442058d07768bca5b20f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "86a4ab87569b4c5e1f4799835286b757f76e044f557ca75a41e1b5d26fddf692"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "86a4ab87569b4c5e1f4799835286b757f76e044f557ca75a41e1b5d26fddf692"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86a4ab87569b4c5e1f4799835286b757f76e044f557ca75a41e1b5d26fddf692"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d95ea5a3d0753fe5f157862f127f9f8d820156b4a92db661a79e59a12d1d54b9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9e88ed1c63b3f0e3c051afe2b6b4ebcb066fa861d31d4b3abf67af6ce943c2bc"
  end

  depends_on "go" => :build

  conflicts_with "rye", because: "both install `rye` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = %W[-X github.com/refaktor/rye/runner.Version=#{version}]

    system "go", "build", *std_go_args(ldflags:, output: bin/"rye")
    bin.install_symlink "rye" => "ryelang" # for backward compatibility
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rye --version")

    (testpath/"hello.rye").write <<~RYE
      "Hello World" .replace "World" "Mars" |print
      "12 8 12 16 8 6" .load .unique .sum |print
    RYE
    assert_path_exists testpath/"hello.rye"
    output = shell_output("#{bin}/rye hello.rye 2>&1")
    assert_match "Hello Mars\n42", output.strip
  end
end
