class Toast < Formula
  desc "Tool for running tasks in containers"
  homepage "https://github.com/stepchowfun/toast"
  url "https://github.com/stepchowfun/toast/archive/refs/tags/v0.48.1.tar.gz"
  sha256 "ca7e7f37410ce1e6e168f037d5d201527c373cac35cf3e1262a5cbd760433afe"
  license "MIT"
  head "https://github.com/stepchowfun/toast.git", branch: "main"

  bottle do
    manifest_sha256 "2e8812bf2e329dfb9de371dab69270c72a1658d75b210bf80b573a9687ab16db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7396551189793fec3df3e0522a0cb1cf433b65f15623a99eb6865da90870a421"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d96cdfd7b19849cb671944e771c0e4dda6d83745eac7230447e46293cffbd90"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf8f25bf6664a12a4f7c71a9124303c88452b647aed1ce6aceed5bb93b908ce6"
    sha256 cellar: :any,                 arm64_linux:       "2ff7d2395e4cdbdc7af911a507e19acc5b644c915703590d733186834978eb24"
    sha256 cellar: :any,                 x86_64_linux:      "51c1e0decc0c8ea1ef95962d43b69119117a0724475a6bd4ac6e4a22fce35acf"
  end

  depends_on "rust" => :build

  conflicts_with "libgsm", because: "both install `toast` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"toast.yml").write <<~YAML
      image: alpine
      tasks:
        homebrew_test:
          description: brewtest
          command: echo hello
    YAML

    assert_match "homebrew_test", shell_output("#{bin}/toast --list")
  end
end
