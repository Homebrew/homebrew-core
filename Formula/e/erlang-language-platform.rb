class ErlangLanguagePlatform < Formula
  desc "LSP server and CLI for the Erlang programming language"
  homepage "https://whatsapp.github.io/erlang-language-platform/"
  # We require the submodules, so we fetch via git
  url "https://github.com/WhatsApp/erlang-language-platform.git",
      tag:      "2026-11-30",
      revision: "6399010a0a40c62962828bb5d2c683c09dafc985"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/WhatsApp/erlang-language-platform.git", branch: "main"

  bottle do
    manifest_sha256 "33e085124e51772511b658630a978956245161cb676ef04b92673324e48ff3fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e13e28fab63a99c0fec4e98f5ea69ac1771a2d7dc8ea4f77d8de57dec88ceb73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c991a0dc548e3f880f9c849434fde39866bab18d5bbb30c2f24077b77193f2e3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c98c1cc95d82898bb375c1998fec635f6f85075da5519c03ad7f30b85ac05417"
    sha256 cellar: :any,                 arm64_linux:       "861dc1134480e9574b392436eddb4b19967b4e94f87bc8fce61d12454f8a85a8"
    sha256 cellar: :any,                 x86_64_linux:      "ee66b99f472370acee992f6151ec12ab1e21c6c5db7906e418f584eca08920ba"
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
