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
    manifest_sha256 "b568a9e29bd60129c6ecd15a613805167f207cb864a31164a20082549a6d2dbc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c379fd907a998e72ecd52bbcfeff73b5de05967f680374ef3328c4fe996b23c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "84c3099d71d67e99f9ce888b1a46118afec0a23555225d80428d485ac52f64b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd15af713d203eec8d9e359e21c95b534670aed13576d28fd0f0bffd2af6d03e"
    sha256 cellar: :any,                 arm64_linux:       "9238701e9cd49878f615b115cac19a2c2f5e526f2d62d04be392af9ae22ace61"
    sha256 cellar: :any,                 x86_64_linux:      "3e818dba8ecc18b90f6da740fb9bce2b3c9ca0bf4e0961d14716a8cee61fcc71"
  end

  depends_on "rust" => :build
  depends_on "sbt" => :build
  depends_on "scala" => :build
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
    # The manifest is a workspace manifest, there's nothing "installable"
    build_args = ["build", "--release"]
    system "cargo", *build_args, *std_cargo_args.reject { |arg| arg["--root"] || arg["--path"] }
    bin.install "target/release/elp"
    generate_completions_from_executable(bin/"elp", "generate-completions")
    bin.env_script_all_files libexec, PATH: "#{formula_opt_bin("erlang")}:${PATH}"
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
