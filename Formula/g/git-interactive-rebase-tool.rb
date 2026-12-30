class GitInteractiveRebaseTool < Formula
  desc "Native sequence editor for Git interactive rebase"
  homepage "https://gitrebasetool.mitmaro.ca/"
  url "https://github.com/MitMaro/git-interactive-rebase-tool/archive/refs/tags/2.4.1.tar.gz"
  sha256 "0b1ba68a1ba1548f44209ce1228d17d6d5768d72ffa991909771df8e9d42d70d"
  license "GPL-3.0-or-later"
  revision 5

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "60dc9e2ef2aecefd11af429acf5eddfc9deb6f0c42f03fd75d7806e062f4803c"
    sha256 cellar: :any, arm64_golden_gate: "b6718621c779ad09366fa8b31191aab58a57c19d9abbcc86562d716065c162e5"
    sha256 cellar: :any, arm64_tahoe:       "9a1ced6b21fae2b4609359caefe9697d82ecdfc5c1cfdb9c28b71a711895181d"
    sha256 cellar: :any, arm64_sequoia:     "ed0dea6aa5bfd752dcb4f3cf54b451b5c14725d0603f35f309cd4ad500dfa526"
    sha256 cellar: :any, arm64_linux:       "d320927a3133de27d18bb2a0aaca79772c91bb16763426fcf3de1c9abeffb5f2"
    sha256 cellar: :any, x86_64_linux:      "b79ddff4ae4afe5fa234936d36e927a0e43784abb0d424169eaf2e90e70dd14c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/MitMaro/git-interactive-rebase-tool/pull/991

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # support libgit2 1.9
  patch do
    url "https://github.com/MitMaro/git-interactive-rebase-tool/commit/f3193b3faae665605d6bac4c1bafa798d3d241ae.patch?full_index=1"
    sha256 "32c6cc976407c0d2f41e434e35274f86d64b8b396ed18927c833af656551ebd3"
    type :backport
    resolves "https://github.com/MitMaro/git-interactive-rebase-tool/pull/948"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "io/console"
    require "utils/linkage"

    mkdir testpath/"repo" do
      system "git", "init"
    end

    (testpath/"repo/.git/rebase-merge/git-rebase-todo").write <<~EOS
      noop
    EOS

    expected_git_rebase_todo = <<~EOS
      noop
    EOS

    env = { "GIT_DIR" => testpath/"repo/.git/" }
    executable = bin/"interactive-rebase-tool"
    todo_file = testpath/"repo/.git/rebase-merge/git-rebase-todo"

    _, _, pid = PTY.spawn(env, executable, todo_file)
    Process.wait(pid)

    assert_equal 0, $CHILD_STATUS.exitstatus
    assert_equal expected_git_rebase_todo, todo_file.read

    [
      dep("libgit2").opt_lib/shared_library("libgit2"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"interactive-rebase-tool", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
