class ErlangLanguagePlatform < Formula
  desc "LSP server and CLI for the Erlang programming language"
  homepage "https://whatsapp.github.io/erlang-language-platform/"
  # We require the submodules, so we fetch via git
  url "https://github.com/WhatsApp/erlang-language-platform.git",
      tag:      "2026-12-14",
      revision: "69426e4913240e0a5d473d09ff4d40122816845a"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/WhatsApp/erlang-language-platform.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "a39e35086ae91d35085b236b280f6e76c664a4a12e849e82a300611b30d87d8a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0a03308f9c0e53b17474ee3ab7f40c6488f7645430b64cb6e4b27da579c2a32"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f0c4422cbb1e9faf76e983b64590fa0e0155f0697928e965a67982532b447e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1c8808670db65ad1ae8b877f79ad74d7abf8fb27c323b67d182524d540535f1"
    sha256 cellar: :any,                 arm64_linux:       "29e862998ce1a962554268ef032c2d0fd9fd0bab6203a5cd986b1513ac6746ec"
    sha256 cellar: :any,                 x86_64_linux:      "c99d639e1166b04848a1d6075be52264c9b2cbef59cd6ac82fbf999576f87bee"
  end

  depends_on "rust" => :build
  depends_on "sbt" => :build
  depends_on "erlang"
  depends_on "openjdk"
  depends_on "rebar3"

  deny_network_access!

  def fetch
    # Build eqwalizer and copy the relevant artifacts to the buildpath
    cd "eqwalizer/eqwalizer" do
      # TODO: See if possible to prefetch dependencies and run build offline
      # https://github.com/sbt/sbt/wiki/User-Stories:--Offline-mode-and-Dependency-Locking
      system "sbt", "assembly"
      cp Dir["target/scala-*/eqwalizer.jar"].first, buildpath/"eqwalizer.jar"
    end
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Build ELP, using the generated artifacts
    ENV["ELP_EQWALIZER_PATH"] = buildpath/"eqwalizer.jar"
    ENV["EQWALIZER_DIR"] = "eqwalizer/eqwalizer_support"
    system "cargo", "install", *std_cargo_args(path: "crates/elp")
    generate_completions_from_executable(bin/"elp", "generate-completions")
  end

  test do
    # Test version
    assert_match version.to_s, shell_output("#{bin}/elp version")

    # Test ELP diagnostic detection
    (testpath/"my_module.erl").write <<~ERL
      -module(my_module).
      -moduledoc """
      This is a test module.
      """.
      -export([test_function/0]).

      -doc """
      This is a test function
      """.
      test_function() ->
          X = 42,
          ok.
    ERL

    # Run ELP lint to detect diagnostics
    output = shell_output("#{bin}/elp lint")

    # Verify that ELP detected the unused variable diagnostic
    assert_match("variable 'X' is unused", output)

    # Test Eqwalizer integration
    ENV["JAVA_HOME"] = Language::Java.java_home

    (testpath/"my_typed_module.erl").write <<~ERL
      -module(my_typed_module).
      -export([test_function/0]).

      -spec test_function() -> string().
      test_function() ->
          42.
    ERL

    # Run ELP lint to detect diagnostics
    output = shell_output("#{bin}/elp eqwalize my_typed_module")

    # Verify that ELP detected the type mismatch
    assert_match("incompatible_types", output)
  end
end
