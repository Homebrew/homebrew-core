class RocqElpi < Formula
  desc "Elpi extension language for Rocq"
  homepage "https://github.com/LPCIC/coq-elpi"
  # Update resources based on https://github.com/LPCIC/coq-elpi/blob/v#{version}/rocq-elpi.opam#L18-L26
  url "https://github.com/LPCIC/coq-elpi/releases/download/v3.7.0/rocq-elpi-3.7.0.tar.gz"
  sha256 "56c8279b16fdc01d972aab28bbe672a3c93067d497cde98884d8305ea65a6a5a"
  license "LGPL-2.1-or-later"
  compatibility_version 6

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c494ed596982847c800c818824aa7805ad9ad3fa087854fdd2320b4624d679ce"
    sha256 arm64_golden_gate: "ffd404ffd4a781379d0d69c5bebdca461aec61e3320601cd38082f9dae751f57"
    sha256 arm64_tahoe:       "83dea0546e214eb04530f1a86dc9d056764b74b60048649dcde3a9f6b2073012"
    sha256 arm64_sequoia:     "51f2af5496c857f970e43e0c362908e9c9f5f95b42d6d5c94c38b5eaa2f4ed2e"
    sha256 arm64_linux:       "2ec3c86ba90744e08b05480899a502e16224e9830a382b494d0dde908e24a279"
    sha256 x86_64_linux:      "bbb7bdb498bfbbf10661a698bd6c19af65750538043d5092b43ac68ae19d210d"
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
