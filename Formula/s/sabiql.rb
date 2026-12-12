class Sabiql < Formula
  desc "Fast, safe-by-design, driverless, Vim-first DB TUI with ER diagrams"
  homepage "https://github.com/riii111/sabiql"
  url "https://github.com/riii111/sabiql/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "5082190589f30d834c3afb858f7ae9a17d38c86a2280d55b0899fa5b2203fbe3"
  license "MIT"

  bottle do
    manifest_sha256 "c26b416b57b55ac5651689db8ea96be8963cfaa6c1e756be27053609dcd56807"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9baa8e960f6bd46d4bc9f7e743f77d5a4cffba4512f8905e392ab42ae0185f74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "392b4f5ae6fb230a46fe1231458f5e5d98d5185972630179d90ef6b7430bca69"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af076e5e368424fb86361642e123fb027dd2df1d2f399aa96cfbaa60819f69d8"
    sha256 cellar: :any,                 arm64_linux:       "37063e33290f9c5daaa027a1368d47b0afac343f7c8ad98ec4bc663e93544254"
    sha256 cellar: :any,                 x86_64_linux:      "955016edab0220b09da7d7b43a6bde3ecc36dd5ea924eee726e6bdd1d84b833f"
  end

  depends_on "rust" => :build

  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args
  end

  def caveats
    <<~EOS
      PostgreSQL and MySQL support require psql or mysql in PATH.
      ER diagram export requires Graphviz in PATH.
    EOS
  end

  test do
    # sabiql is a TUI application, so only its non-interactive CLI behavior is tested.
    assert_match version.to_s, shell_output("#{bin}/sabiql --version")
    output = shell_output("#{bin}/sabiql update 2>&1", 1)
    assert_match "brew upgrade sabiql", output
  end
end
