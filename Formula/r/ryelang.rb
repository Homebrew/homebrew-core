class Ryelang < Formula
  desc "Rye is a homoiconic programming language focused on fluid expressions"
  homepage "https://ryelang.org/"
  url "https://github.com/refaktor/rye/archive/refs/tags/v0.2.86.tar.gz"
  sha256 "bec72edbf712511be054c2a0b7579d54ea9c1a5ba580e40f10b4f675d580d857"
  license "BSD-3-Clause"
  head "https://github.com/refaktor/rye.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f02facced01b51534be888c4bbcfd19039a579eca71e0a7706f991e8c5a207f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f72b17e79c799343360cf926d35ade29ae98f35ef99cd28473525d55c21c631b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fbde554a5f943563cc876f16eb53da4586ac49ca607c68ec137660481a4f5223"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dd49bbce0759b84f1c0bd29c7c054f194123041c1cedc62ca20ee128296731b8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ecd1354b5ef17ffcde89a8f331071d0a9fda71831212c43c32600fecc95fd3ad"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "2ada61226cb05cf17df98c6fb04bb2b21702b75611a699418c6dae764a37c0a8"
  end

  depends_on "go" => :build

  conflicts_with "rye", because: "both install `rye` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"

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
