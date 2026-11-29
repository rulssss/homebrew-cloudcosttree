class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a real, intentional non-SPDX (proprietary)
  # license, not a placeholder for "unknown."
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.31/cloudcosttree-darwin-arm64"
      sha256 "ec2180a26243480e44389075147170786009e25fd0add2da07cc2190e6470dbc"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.31/cloudcosttree-darwin-amd64"
      sha256 "32409e4f41277469f6d26436852ab77f50596365e06ea816b125bf0a9fc4fc0c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.31/cloudcosttree-linux-arm64"
      sha256 "4c3bfa960bcd17b2a3aff8abd1651390cbcd81bc77e0fbe6d52872525c4d6dd9"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.31/cloudcosttree-linux-amd64"
      sha256 "ed2ea5ffac513d4e6a33353fd36bd47bc5fcdba1d30124d7f41c598bdffb9974"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.31/prices.json"
    sha256 "6e975fdc63c62329dfb7e2bf3d793733312e2787138787c43ca7b7c2faaffe88"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
