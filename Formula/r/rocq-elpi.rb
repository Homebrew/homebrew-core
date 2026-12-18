class RocqElpi < Formula
  desc "Elpi extension language for Rocq"
  homepage "https://github.com/LPCIC/coq-elpi"
  # Update resources based on https://github.com/LPCIC/coq-elpi/blob/v#{version}/rocq-elpi.opam#L18-L26
  url "https://github.com/LPCIC/coq-elpi/releases/download/v3.8.0/rocq-elpi-3.8.0.tar.gz"
  sha256 "5c386e952e931ab94300591c3b94fc98897f25fc6e38fff5ea228fc944f253cd"
  license "LGPL-2.1-or-later"
  compatibility_version 7

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c249f86c1bbf93b7befba0724644d729688311750dad9a4ec99d17f5a238a12e"
    sha256 arm64_golden_gate: "e857336cc09c413c8ef6ef9fceeaa5a50161d366ed18d1c602448e064f4304b1"
    sha256 arm64_tahoe:       "f1e68c26d38f7698ea2ee7f50d63f477b003ac9b92b771c03e46b1594bef9d39"
    sha256 arm64_sequoia:     "4df6e52142fd5ac77323e48c915899302b825cb7bb818bb56b075aacdc915811"
    sha256 arm64_linux:       "6c96b74401703092062acf36d0a015c886ce91a30aa224041852aca01c4d0ef4"
    sha256 x86_64_linux:      "06d922c15264f79938fe2da4fd891dd4be4346a90b4d613d62dac2a3cbe96fc1"
  end

  depends_on "dune" => :build
  depends_on "ocaml" => :build
  depends_on "opam" => :build
  depends_on "ocaml-findlib"
  depends_on "rocq"

  # NOTE: Resources are just used to provide version numbers for `opam install`
  # since we hit a build error when trying to install from tarball directly.
  # The result is similar to using `--deps-only` in other formulae. We can't
  # run that here as it installs a duplicate copy of `rocq`.
  resource "elpi" do
    url "https://raw.githubusercontent.com/LPCIC/elpi/refs/tags/v4.1.1/elpi.opam"
    sha256 "fb7e5df93d012c2803196751107036ce8c8bcee84644410a455d99700ec512e9"
  end

  resource "ppx_optcomp" do
    url "https://raw.githubusercontent.com/janestreet/ppx_optcomp/refs/tags/v0.17.1/ppx_optcomp.opam"
    sha256 "59af9cf06bdc1d2682de3eb95bd179e48659d4dc76bd60e15feb5fbe07d42400"
  end

  allow_network_access! :build

  def install
    # Use libexec as root to avoid risk of moving non-relocatable binaries
    with_env(OPAMROOT: libexec, OPAMYES: "1", OPAMNODEPEXTS: "1", OPAMNOSELFUPGRADE: "1") do
      system "opam", "init", "--compiler=ocaml-system", "--disable-sandboxing", "--no-setup"
      elpi_version = resource("elpi").version
      ppx_optcomp_version = resource("ppx_optcomp").version
      system "opam", "install", "elpi.#{elpi_version}", "ppx_optcomp.v#{ppx_optcomp_version}"
    end

    # Only keep packages needed at runtime but leave them in libexec to avoid
    # incompatible versions causing issues with other OCaml-based formulae
    rm_r(libexec.children - [libexec/"ocaml-system"])
    rm_r(libexec/"ocaml-system/.opam-switch")

    # Add symlinks to reduce subdirectories in path needed to use rocq-elpi
    libexec.install_symlink libexec.glob("ocaml-system/*")

    # `ocamlfind` 1.9.9 writes relative paths, which resolve against the working
    # directory rather than the switch.
    inreplace libexec/"ocaml-system/lib/findlib.conf" do |s|
      s.gsub!(/^destdir=.*/, "destdir=\"#{libexec}/lib\"")
      s.gsub!(/^path=.*/, "path=\"#{HOMEBREW_PREFIX}/lib/ocaml:#{libexec}/lib\"")
    end

    ENV["OCAMLFIND_CONF"] = libexec/"lib/findlib.conf"

    system "dune", "build", "-p", name, "@install"
    system "dune", "install", name, "--prefix=#{prefix}",
                                    "--libdir=#{lib}/ocaml",
                                    "--mandir=#{man}",
                                    "--docdir=#{doc.parent}"
    pkgshare.install "examples/example_data_base.v"
  end

  def caveats
    <<~CAVEATS
      Rocq needs help finding ML files installed inside `#{opt_libexec}/lib`.
      This can be done by passing `-I #{opt_libexec}/lib` as an argument.
      Alternatively, you can add the directory to OCAMLPATH, e.g.
        export OCAMLPATH="#{opt_libexec}/lib:$OCAMLPATH"
      or use the included findlib configuration file, e.g.
        export OCAMLFIND_CONF="#{opt_libexec}/lib/findlib.conf"
    CAVEATS
  end

  test do
    ENV["OCAMLFIND_CONF"] = libexec/"lib/findlib.conf"
    cp pkgshare/"example_data_base.v", testpath
    space = " "
    assert_equal <<~TEXT, shell_output("#{formula_opt_bin("rocq")}/rocq compile example_data_base.v")
      The Db contains [phone_prefix USA 1]
      Phone prefix for USA is 1
      The Db contains#{space}
      [phone_prefix USA 1, phone_prefix France 33, phone_prefix Italy 39]
      Phone prefix for France is 33
      sweet!
      brr
      yummy!
    TEXT
  end
end
