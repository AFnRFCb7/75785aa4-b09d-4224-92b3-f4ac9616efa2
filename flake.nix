{
    inputs = { sequential.url = "github:AFnRFCb7/404a4e0b-3126-4dcc-a59b-5590bc5917f6" ; } ;
    outputs =
        { self , sequential } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixOSTest : { alien ? null , runtime-inputs , text } @setup : { channels , exports , input , meta , mounts , name , output , passthru , posts , runtime-environment , runtime-inputs , text } @application : { arguments , exports , standard-input } @runtime : { implementation , status } : { expected , normalization } @standard-output : { expected , normalization } @standard-error : { runtime-inputs , text } @verification : { runtime-inputs , text } @post-verification :
                                    let
                                        archive-directory = "${ check-directory }/archive" ;
                                        channels-directory = "${ archive-directory }/channels" ;
                                        check-directory = "/build/check" ;
                                        host-directory = "/tmp/2273272985272428/0000000000000000" ;
                                        expected-directory = "${ check-directory }/expected" ;
                                        observed-directory = "${ check-directory }/observed" ;
                                        posts-directory = "${ check-directory }/posts" ;
                                        in
                                            runNixOSTest
                                                {
                                                    name = "check" ;
                                                    nodes =
                                                        let
                                                            client =
                                                                { config , lib , pkgs , ... } @module :
                                                                    {
                                                                        config =
                                                                            {
                                                                                application =
                                                                                    pkgs.writeShellApplication
                                                                                        {
                                                                                            name = "application" ;
                                                                                            runtimeInputs = [ ( config.write-lazy-shell-application ( application ) ) ] ;
                                                                                            text =
                                                                                                ''
                                                                                                    exec ${ name } "$@"
                                                                                                '' ;
                                                                                        } ;
                                                                                environment.systemPackages =
                                                                                    [
                                                                                        (
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "application" ;
                                                                                                    runtimeInputs =
                                                                                                        [
                                                                                                            config.application
                                                                                                            pkgs.coreutils
                                                                                                            pkgs.diffutils
                                                                                                        ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            mkdir --parents ${ observed-directory }/application
                                                                                                            ${ builtins.concatStringsSep "\n" ( lib.mapAttrsToList ( name : value : "export ${ name }=${ lib.escapeShellArg value }" ) runtime.exports ) }
                                                                                                            if application ${ lib.escapeShellArgs runtime.arguments } ${ if builtins.typeOf runtime.standard-input == "null" then "" else "< ${ builtins.toFile "standard-input" ( builtins.toString runtime.standard-input ) }" } > ${ observed-directory }/application/standard-output 2> ${ observed-directory }/application/standard-error
                                                                                                            then
                                                                                                                echo "$?" > ${ observed-directory }/application/status
                                                                                                            else
                                                                                                                echo "$?" > ${ observed-directory }/application/status
                                                                                                            fi
                                                                                                        '' ;
                                                                                                }
                                                                                        )
                                                                                        (
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "post-verification" ;
                                                                                                    runtimeInputs =
                                                                                                        [
                                                                                                            config.post-verification
                                                                                                            pkgs.coreutils
                                                                                                            pkgs.diffutils
                                                                                                            pkgs.findutils
                                                                                                            pkgs.util-linux
                                                                                                        ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            trap 'rm --recursive --force ${ check-directory }' EXIT
                                                                                                            while [[ -d ${ host-directory } ]]
                                                                                                            do
                                                                                                                sleep 1
                                                                                                            done
                                                                                                            mkdir --parents ${ expected-directory }/post-verification
                                                                                                            touch ${ expected-directory }/post-verification/standard-error
                                                                                                            touch ${ expected-directory }/post-verification/standard-output
                                                                                                            echo 0 > ${ expected-directory }/post-verification/status
                                                                                                            mkdir --parents ${ observed-directory }/post-verification
                                                                                                            if post-verification > ${ observed-directory }/post-verification/standard-output 2> ${ observed-directory }/post-verification/standard-error
                                                                                                            then
                                                                                                                echo "$?" > ${ observed-directory }/post-verification/status
                                                                                                            else
                                                                                                                echo "$?" > ${ observed-directory }/post-verification/status
                                                                                                            fi
                                                                                                            diff --recursive --unified ${ expected-directory } ${ observed-directory }
                                                                                                        '' ;
                                                                                                }
                                                                                        )
                                                                                        (
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "setup" ;
                                                                                                    runtimeInputs =
                                                                                                        [
                                                                                                            config.setup
                                                                                                            config.sequential.packages.setup
                                                                                                            pkgs.coreutils
                                                                                                            pkgs.diffutils
                                                                                                        ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            sequential
                                                                                                            mkdir --parents ${ expected-directory }/setup
                                                                                                            touch ${ expected-directory }/setup/standard-error
                                                                                                            touch ${ expected-directory }/setup/standard-output
                                                                                                            echo 0 > ${ expected-directory }/setup/status
                                                                                                            mkdir --parents ${ observed-directory }/setup
                                                                                                            if setup > ${ observed-directory }/setup/standard-output 2> ${ observed-directory }/setup/standard-error
                                                                                                            then
                                                                                                                echo "$?" > ${ observed-directory }/setup/status
                                                                                                            else
                                                                                                                echo "$?" > ${ observed-directory }/setup/status
                                                                                                            fi
                                                                                                            diff --recursive --unified ${ expected-directory } ${ observed-directory }
                                                                                                        '' ;
                                                                                                }
                                                                                        )
                                                                                        (
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "verification" ;
                                                                                                    runtimeInputs =
                                                                                                        [
                                                                                                            config.verification
                                                                                                            pkgs.coreutils
                                                                                                            pkgs.diffutils
                                                                                                            pkgs.jq
                                                                                                        ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.genList ( index : ''while [[ ! -d ${ host-directory }/posts/${ builtins.toString index } ]] ; do sleep 1s ; done '' ) ( builtins.length posts ) ) }
                                                                                                            cp --recursive ${ host-directory } ${ archive-directory }
                                                                                                            mkdir --parents ${ expected-directory }/application
                                                                                                            touch ${ expected-directory }/application/standard-error
                                                                                                            touch ${ expected-directory }/application/standard-output
                                                                                                            echo ${ builtins.toString status } > ${ expected-directory }/application/status
                                                                                                            mkdir --parents ${ expected-directory }/verification
                                                                                                            touch ${ expected-directory }/verification/standard-error
                                                                                                            touch ${ expected-directory }/verification/standard-output
                                                                                                            echo 0 > ${ expected-directory }/verification/status
                                                                                                            mkdir --parents ${ observed-directory }/verification
                                                                                                            if verification > ${ observed-directory }/verification/standard-output 2> ${ observed-directory }/verification/standard-error
                                                                                                            then
                                                                                                                echo "$?" > ${ observed-directory }/verification/status
                                                                                                            else
                                                                                                                echo "$?" > ${ observed-directory }/verification/status
                                                                                                            fi
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ ! -f "${ channels-directory }/${ name }/standard-error/mount" ]] ; then echo no ${ name } expected standard-error ; exit 9 ; fi'' ) standard-error.expected ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ ! -f "${ channels-directory }/${ name }/standard-output/mount" ]] ; then echo no ${ name } expected standard-output ; exit 9 ; fi'' ) standard-output.expected ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ ! -f "${ channels-directory }/${ name }/standard-error/mount" ]] ; then echo no ${ name } normalization standard-error ; exit 9 ; fi'' ) standard-error.normalization ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ ! -f "${ channels-directory }/${ name }/standard-output/mount" ]] ; then echo no ${ name } normalization standard-output ; exit 9 ; fi'' ) standard-output.normalization ) ) }
                                                                                                            find ${ channels-directory } -mindepth 1 -maxdepth 1 -type d | sort | while read -r FILE
                                                                                                            do
                                                                                                                #shellcheck disable=SC2034
                                                                                                                CHANNEL="$( basename "$FILE" )"
                                                                                                                ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ "$CHANNEL" == "${ name }" ]] ; then mkdir --parents "${ expected-directory }/channels/$CHANNEL/standard-error" ; cat ${ builtins.toFile "expected" value } > "${ expected-directory }/channels/$CHANNEL/standard-error/mount" ; fi'' ) standard-error.expected ) ) }
                                                                                                                ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ "$CHANNEL" == "${ name }" ]] ; then mkdir --parents "${ expected-directory }/channels/$CHANNEL/standard-output" ; cat ${ builtins.toFile "expected" value } > "${ expected-directory }/channels/$CHANNEL/standard-output/mount" ; fi'' ) standard-output.expected ) ) }
                                                                                                                if [[ ! -f "${ expected-directory }/channels/$CHANNEL/standard-error/mount" ]]
                                                                                                                then
                                                                                                                    mkdir --parents "${ expected-directory }/channels/$CHANNEL/standard-error"
                                                                                                                    touch "${ expected-directory }/channels/$CHANNEL/standard-error/mount"
                                                                                                                fi
                                                                                                                if [[ ! -f "${ expected-directory }/channels/$CHANNEL/standard-output/mount" ]]
                                                                                                                then
                                                                                                                    mkdir --parents "${ expected-directory }/channels/$CHANNEL/standard-output"
                                                                                                                    touch "${ expected-directory }/channels/$CHANNEL/standard-output/mount"
                                                                                                                fi
                                                                                                                ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : { runtime-inputs , text } : ''if [[ "$CHANNEL" == "${ name }" ]] ; then mkdir --parents "${ observed-directory }/channels/$CHANNEL/standard-error" ; ${ pkgs.writeShellApplication { name = "normalization" ; runtimeEnv = { HOST_DIRECTORY = archive-directory ; } ; runtimeInputs = runtime-inputs module ; text = text ; } }/bin/normalization "$FILE/standard-error/mount" > "${ observed-directory }/channels/$CHANNEL/standard-error/mount" ; fi'' ) standard-error.normalization ) ) }
                                                                                                                ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : { runtime-inputs , text } : ''if [[ "$CHANNEL" == "${ name }" ]] ; then mkdir --parents "${ observed-directory }/channels/$CHANNEL/standard-output" ; ${ pkgs.writeShellApplication { name = "normalization" ; runtimeEnv = { HOST_DIRECTORY = archive-directory ; } ; runtimeInputs = runtime-inputs module ; text = text ; } }/bin/normalization "$FILE/standard-output/mount" > "${ observed-directory }/channels/$CHANNEL/standard-output/mount" ; fi'' ) standard-output.normalization ) ) }
                                                                                                                if [[ ! -f "${ observed-directory }/channels/$CHANNEL/standard-error/mount" ]]
                                                                                                                then
                                                                                                                    mkdir --parents "${ observed-directory }/channels/$CHANNEL/standard-error"
                                                                                                                    cat "$FILE/standard-error/mount" > "${ observed-directory }/channels/$CHANNEL/standard-error/mount"
                                                                                                                fi
                                                                                                                if [[ ! -f "${ observed-directory }/channels/$CHANNEL/standard-output/mount" ]]
                                                                                                                then
                                                                                                                    mkdir --parents "${ observed-directory }/channels/$CHANNEL/standard-output"
                                                                                                                    cat "$FILE/standard-output/mount" > "${ observed-directory }/channels/$CHANNEL/standard-output/mount"
                                                                                                                fi
                                                                                                            done
                                                                                                            if ! diff --recursive --unified "${ expected-directory }" "${ observed-directory }"
                                                                                                            then
                                                                                                                find ${ channels-directory } -type f | while read -r FILE
                                                                                                                do
                                                                                                                    echo
                                                                                                                    echo "$FILE" >&2
                                                                                                                    od --address-radix=none --format=x1c "$FILE"
                                                                                                                done
                                                                                                                exit 9
                                                                                                            fi
                                                                                                            diff --recursive --unified ${ expected-directory } ${ observed-directory }
                                                                                                            mkdir --parents ${ posts-directory }
                                                                                                        '' ;
                                                                                                }
                                                                                        )
                                                                                    ] ;
                                                                                post-verification =
                                                                                    pkgs.writeShellApplication
                                                                                        {

                                                                                            name = "post-verification" ;
                                                                                            runtimeInputs = post-verification.runtime-inputs module ;
                                                                                            text = post-verification.text ;
                                                                                        } ;
                                                                                setup =
                                                                                    pkgs.writeShellApplication
                                                                                        {
                                                                                            name = "setup" ;
                                                                                            runtimeInputs = setup.runtime-inputs module;
                                                                                            text = setup.text ;
                                                                                        } ;
                                                                                verification =
                                                                                    pkgs.writeShellApplication
                                                                                        {

                                                                                            name = "verification" ;
                                                                                            runtimeInputs = verification.runtime-inputs module ;
                                                                                            text = verification.text ;
                                                                                        } ;
                                                                            } ;
                                                                        imports = [ implementation ] ;
                                                                        options =
                                                                            {
                                                                                application = lib.mkOption { type = lib.types.package ; } ;
                                                                                post-verification = lib.mkOption { type = lib.types.package ; } ;
                                                                                setup = lib.mkOption { type = lib.types.package ; } ;
                                                                                verification = lib.mkOption { type = lib.types.package ; } ;
                                                                            } ;
                                                                    } ;
                                                        in ( if builtins.typeOf alien == "lambda" then { alien = alien ; } else { } ) // { client = client ; } ;
                                                    testScript =
                                                        ''
                                                            ${ if builtins.typeOf alien == "lambda" then ''alien.wait_for_unit("alien.service")'' else "" }
                                                            client.wait_for_unit("multi-user.target")
                                                            client.succeed("setup")
                                                            client.succeed("application")
                                                            ${ if builtins.typeOf alien == "lambda" then ''alien.succeed("verification")'' else "" }
                                                            client.succeed("verification")
                                                            ${ if builtins.typeOf alien == "lambda" then ''alien.succeed("post-verification")'' else "" }
                                                            client.succeed("post-verification")
                                                        '' ;
                                                } ;
                            implementation =
                                { pkgs , lib , config , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.write-lazy-shell-application =
                                                        { channels , exports , input , meta , mounts , name , passthru , output , posts , runtime-environment , runtime-inputs , text } :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    meta = meta module ;
                                                                    name = name ;
                                                                    passthru = passthru module ;
                                                                    runtimeEnv = runtime-environment module ;
                                                                    runtimeInputs =
                                                                        [
                                                                            pkgs.coreutils
                                                                            pkgs.jq
                                                                            config.sequential.packages.use
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "cleanup" ;
                                                                                        runtimeInputs = [ pkgs.coreutils pkgs.findutils ] ;
                                                                                        text =
                                                                                            let
                                                                                                generator =
                                                                                                    index :
                                                                                                        let
                                                                                                            post =
                                                                                                                pkgs.writeShellApplication
                                                                                                                    {
                                                                                                                        name = "post" ;
                                                                                                                        runtimeInputs =
                                                                                                                            [
                                                                                                                                pkgs.coreutils
                                                                                                                                ( pkgs.writeShellApplication { name = "post" ; runtimeInputs = value.runtime-inputs module ; text = value.text ; } )
                                                                                                                            ] ;
                                                                                                                        text =
                                                                                                                            ''
                                                                                                                                : "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"
                                                                                                                                trap 'touch "$HOST_DIRECTORY/posts/${ builtins.toString index }/FLAG"' EXIT
                                                                                                                                if post > "$HOST_DIRECTORY/posts/${ builtins.toString index }/standard-output" 2> "$HOST_DIRECTORY/posts/${ builtins.toString index }/standard-error"
                                                                                                                                then
                                                                                                                                    echo "$?" > "$HOST_DIRECTORY/posts/${ builtins.toString index }/status"
                                                                                                                                else
                                                                                                                                    echo "$?" > "$HOST_DIRECTORY/posts/${ builtins.toString index }/status"
                                                                                                                                fi
                                                                                                                            '' ;
                                                                                                                    } ;
                                                                                                            value = builtins.elemAt posts index ;
                                                                                                            in
                                                                                                                [
                                                                                                                    ''
                                                                                                                        mkdir --parents "$HOST_DIRECTORY/posts/${ builtins.toString index }/nohup"
                                                                                                                    ''
                                                                                                                    ''
                                                                                                                        nohup ${ post }/bin/post > "$HOST_DIRECTORY/posts/${ builtins.toString index }/nohup/standard-output" 2> "$HOST_DIRECTORY/posts/${ builtins.toString index }/nohup/standard-error" &
                                                                                                                    ''
                                                                                                                ] ;
                                                                                                in
                                                                                                    ''
                                                                                                        : "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.concatLists ( builtins.genList generator ( builtins.length posts ) ) ) }
                                                                                                        mkdir --parents "$HOST_DIRECTORY/pid/standard-output"
                                                                                                        mkdir --parents "$HOST_DIRECTORY/pid/standard-error"
                                                                                                        while IFS= read -r PID
                                                                                                        do
                                                                                                            kill "$PID" > "$HOST_DIRECTORY/pid/standard-output/$PID" 2> "$HOST_DIRECTORY/pid/standard-error/$PID" || true
                                                                                                        done < "$HOST_DIRECTORY/pipes"
                                                                                                        COUNT=0
                                                                                                        while [[ "$COUNT" -lt ${ builtins.toString ( builtins.length posts ) } ]]
                                                                                                        do
                                                                                                            sleep 1
                                                                                                            COUNT="$( find "$HOST_DIRECTORY/posts" -mindepth 2 -maxdepth 2 -type f -name FLAG | wc --lines )"
                                                                                                        done
                                                                                                        rm --recursive --force "$HOST_DIRECTORY"
                                                                                                    '' ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "make-mounts" ;
                                                                                        runtimeInputs = [ pkgs.coreutils ] ;
                                                                                        text =
                                                                                            let
                                                                                                mappers =
                                                                                                    {
                                                                                                        channels =
                                                                                                            name :
                                                                                                                if builtins.typeOf name == "set" then
                                                                                                                    let
                                                                                                                        name_ = name.name ;
                                                                                                                        standard-error = name.standard-error or null ;
                                                                                                                        standard-output = name.standard-output or null ;
                                                                                                                        in
                                                                                                                            builtins.concatLists
                                                                                                                                [
                                                                                                                                    (
                                                                                                                                        if builtins.typeOf standard-error == "null" then [ ]
                                                                                                                                        else if builtins.typeOf standard-error == "bool" then
                                                                                                                                            [
                                                                                                                                                ''
                                                                                                                                                    mkdir --parents "$HOST_DIRECTORY/channels/${ name_ }/standard-error"
                                                                                                                                                ''
                                                                                                                                                ''
                                                                                                                                                    mkfifo "$HOST_DIRECTORY/channels/${ name_ }/standard-error/mount"
                                                                                                                                                ''
                                                                                                                                            ]
                                                                                                                                        else builtins.throw ( builtins.toJSON { code = "4626453833941841" ; type = builtins.typeOf standard-error ; } )
                                                                                                                                    )
                                                                                                                                    (
                                                                                                                                        if builtins.typeOf standard-output == "null" then [ ]
                                                                                                                                        else if builtins.typeOf standard-output == "bool" then
                                                                                                                                            [
                                                                                                                                                ''
                                                                                                                                                    mkdir --parents "$HOST_DIRECTORY/channels/${ name_ }/standard-output"
                                                                                                                                                ''
                                                                                                                                                ''
                                                                                                                                                    mkfifo "$HOST_DIRECTORY/channels/${ name_ }/standard-output/mount"
                                                                                                                                                ''
                                                                                                                                            ]
                                                                                                                                        else builtins.throw ( builtins.toJSON { code = "4626453833941841" ; type = builtins.typeOf standard-output ; } )
                                                                                                                                    )
                                                                                                                                ]
                                                                                                                else if builtins.typeOf name == "string" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            mkdir --parents "$HOST_DIRECTORY/channels/${ name }/standard-error"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            touch "$HOST_DIRECTORY/channels/${ name }/standard-error/mount"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            mkdir --parents "$HOST_DIRECTORY/channels/${ name }/standard-output"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            touch "$HOST_DIRECTORY/channels/${ name }/standard-output/mount"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else builtins.throw ( builtins.toJSON { code = "4393428963957275" ; type = builtins.typeOf name ; } ) ;
                                                                                                        mounts =
                                                                                                            name : { source , type } :
                                                                                                                if type == "pipe" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            mkdir --parents "$HOST_DIRECTORY/mounts/${ type }/${ name }"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            mkfifo "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else if type == "read-only-bind-directory" || type == "read-write-bind-directory" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            mkdir --parents "${ source }"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else if type == "read-only-bind-file" || type == "read-write-bind-file" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            DIRECTORY="$( dirname "${ source }" )"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            mkdir --parents "$DIRECTORY"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            touch "${ source }"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else if type == "temporary-directory" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            mkdir --parents "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else if type == "temporary-file" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            mkdir --parents "$HOST_DIRECTORY/mounts/${ type }/${ name }"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            touch "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else if type == "memory" then [ ]
                                                                                                                else builtins.throw ( builtins.toJSON { code = 3168899631725869 ; name = name ; source = source ; type = type ; } ) ;
                                                                                                    } ;
                                                                                                in builtins.concatStringsSep "\n" ( builtins.concatLists [ [ '': "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"'' ''mkdir --parents "$HOST_DIRECTORY/mounts"'' ] ( builtins.concatLists ( builtins.attrValues ( builtins.mapAttrs mappers.mounts mounts ) ) ) ( builtins.concatLists ( builtins.map mappers.channels channels ) ) ] ) ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "run-pipes" ;
                                                                                        runtimeInputs = [ pkgs.coreutils ] ;
                                                                                        text =
                                                                                            let
                                                                                                mappers =
                                                                                                    {
                                                                                                        channels =
                                                                                                            name :
                                                                                                                if builtins.typeOf name == "set" then
                                                                                                                    let
                                                                                                                        name_ = name.name ;
                                                                                                                        standard-error = name.standard-error or null ;
                                                                                                                        standard-output = name.standard-output or null ;
                                                                                                                        in
                                                                                                                            builtins.concatLists
                                                                                                                                [
                                                                                                                                    (
                                                                                                                                         if builtins.typeOf standard-error == "null" then [ ]
                                                                                                                                         else if builtins.typeOf standard-error == "bool" then
                                                                                                                                             [
                                                                                                                                                 ''
                                                                                                                                                     nohup cat "$HOST_DIRECTORY/channels/${ name_ }/standard-error/mount" >&2 &
                                                                                                                                                 ''
                                                                                                                                                 ''
                                                                                                                                                     PID="$!"
                                                                                                                                                 ''
                                                                                                                                                 ''
                                                                                                                                                     echo "$PID" >> "$HOST_DIRECTORY/pipes"
                                                                                                                                                 ''
                                                                                                                                             ]
                                                                                                                                         else builtins.throw ( builtins.toJSON { code = "8224238561365595" ; name = name_ ; type = builtins.typeOf standard-error ; } )
                                                                                                                                    )
                                                                                                                                    (
                                                                                                                                        if builtins.typeOf standard-output == "null" then [ ]
                                                                                                                                        else if builtins.typeOf standard-output == "bool" then
                                                                                                                                            [
                                                                                                                                                ''
                                                                                                                                                    nohup cat "$HOST_DIRECTORY/channels/${ name_ }/standard-output/mount" >&1 &
                                                                                                                                                ''
                                                                                                                                                ''
                                                                                                                                                    PID="$!"
                                                                                                                                                ''
                                                                                                                                                ''
                                                                                                                                                    echo "$PID" >> "$HOST_DIRECTORY/pipes"
                                                                                                                                                ''
                                                                                                                                            ]
                                                                                                                                        else builtins.throw ( builtins.toJSON { code = "3365871957158194" ; name = name_ ; type = builtins.typeOf standard-output ; } )
                                                                                                                                    )
                                                                                                                                ]
                                                                                                                else if builtins.typeOf name == "string" then [ ]
                                                                                                                else builtins.throw ( builtins.toJSON { code = "2555298391788779" ; type = builtins.typeOf name ; } ) ;
                                                                                                        mounts =
                                                                                                            name : { source , type } :
                                                                                                                if type == "pipe" then
                                                                                                                    [
                                                                                                                        ''
                                                                                                                            nohup cat "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" >&${ builtins.toString source } &
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            PID="$!"
                                                                                                                        ''
                                                                                                                        ''
                                                                                                                            echo "$PID" >> "$HOST_DIRECTORY/pipes"
                                                                                                                        ''
                                                                                                                    ]
                                                                                                                else [ ] ;
                                                                                                    } ;
                                                                                                in
                                                                                                    builtins.concatStringsSep
                                                                                                        "\n"
                                                                                                        (
                                                                                                            builtins.concatLists
                                                                                                                [
                                                                                                                    [ '': "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"'' ''mkdir --parents "$HOST_DIRECTORY"'' ]
                                                                                                                    (
                                                                                                                        builtins.concatLists
                                                                                                                            (
                                                                                                                                builtins.concatLists
                                                                                                                                    [
                                                                                                                                        ( builtins.attrValues ( builtins.mapAttrs mappers.mounts mounts ) )
                                                                                                                                        ( builtins.map mappers.channels channels )
                                                                                                                                    ]
                                                                                                                            )
                                                                                                                    )
                                                                                                                ]
                                                                                                        ) ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "status" ;
                                                                                        runtimeInputs = [ pkgs.jq ] ;
                                                                                        text =
                                                                                            ''
                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported}"
                                                                                                STATUS="$( jq --raw-output '.output.status' "$STANDARD_OUTPUT_FILE" )"
                                                                                                exit "$STATUS"
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.buildFHSUserEnv
                                                                                    {
                                                                                        extraBwrapArgs =
                                                                                            let
                                                                                                mappers =
                                                                                                    {
                                                                                                        channels =
                                                                                                            name :
                                                                                                                if builtins.typeOf name == "set" then
                                                                                                                    let
                                                                                                                        name_ = name.name ;
                                                                                                                        standard-error = name.standard-error or null ;
                                                                                                                        standard-output = name.standard-output or null ;
                                                                                                                        in
                                                                                                                            builtins.concatLists
                                                                                                                            [
                                                                                                                                (
                                                                                                                                    if builtins.typeOf standard-error == "null" then [ "--bind" "/dev/null" "/channels/${ name_ }/standard-error" ]
                                                                                                                                    else if builtins.typeOf standard-error == "bool" then [ "--bind" "$HOST_DIRECTORY/channels/${ name_ }/standard-error/mount" "/channels/${ name_ }/standard-error" ]
                                                                                                                                    else builtins.throw ( builtins.toJSON { code = "2922154472386272" ; name = name_ ; type = builtins.typeOf standard-error ; } )
                                                                                                                                )
                                                                                                                                (
                                                                                                                                    if builtins.typeOf standard-output == "null" then [ "--bind" "/dev/null" "/channels/${ name_ }/standard-output" ]
                                                                                                                                    else if builtins.typeOf standard-output == "bool" then [ "--bind" "$HOST_DIRECTORY/channels/${ name_ }/standard-output/mount" "/channels/${ name_ }/standard-output" ]
                                                                                                                                    else builtins.throw ( builtins.toJSON { code = "6498985294993893" ; name = name_ ; type = builtins.typeOf standard-output ; } )
                                                                                                                                )
                                                                                                                            ]
                                                                                                                else if builtins.typeOf name == "string" then
                                                                                                                    [
                                                                                                                        "--bind" "$HOST_DIRECTORY/channels/${ name }/standard-error/mount" "/channels/${ name }/standard-error"
                                                                                                                        "--bind" "$HOST_DIRECTORY/channels/${ name }/standard-output/mount" "/channels/${ name }/standard-output"
                                                                                                                    ]
                                                                                                                else builtins.throw ( builtins.toJSON { code = "1328458533838811" ; type = builtins.typeOf name ; } ) ;
                                                                                                        mounts =
                                                                                                            name : { source , type } :
                                                                                                                if type == "memory" then [ "--tmpfs" "/mounts/${ name }" ]
                                                                                                                else if type == "pipe" then [ "--bind" "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" "/mounts/${ name }" ]
                                                                                                                else if type == "temporary-directory" then [ "--bind" "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" "/mounts/${ name }" ]
                                                                                                                else if type == "temporary-file" then [ "--bind" "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" "/mounts/${ name }" ]
                                                                                                                else if type == "read-only-bind-directory" || type == "read-only-bind-file" then [ "--ro-bind" source "/mounts/${ name }" ]
                                                                                                                else if type == "read-write-bind-directory" || type == "read-write-bind-file" then [ "--bind" source "/mounts/${ name }" ]
                                                                                                                else builtins.throw ( builtins.toJSON { code = 7933966189297445 ; name = name ; source = source ; type = type ; } ) ;
                                                                                                    } ;
                                                                                                sequential = [ "--bind" config.sequential.directory config.sequential.directory ];
                                                                                                in ( builtins.concatLists ( builtins.attrValues ( builtins.mapAttrs mappers.mounts mounts ) ) ) ++ ( builtins.concatLists ( builtins.map mappers.channels channels ) ) ++ sequential ;
                                                                                        name = "user-environment" ;
                                                                                        runScript = "application" ;
                                                                                        targetPkgs =
                                                                                            pkgs :
                                                                                                [
                                                                                                    (
                                                                                                        pkgs.writeShellApplication
                                                                                                            {
                                                                                                                name = "application" ;
                                                                                                                runtimeInputs =
                                                                                                                    [
                                                                                                                        pkgs.coreutils
                                                                                                                        pkgs.jq
                                                                                                                        (
                                                                                                                            pkgs.writeShellApplication
                                                                                                                                {
                                                                                                                                    name = "application" ;
                                                                                                                                    runtimeInputs = runtime-inputs module ;
                                                                                                                                    text = text ;
                                                                                                                                }
                                                                                                                        )
                                                                                                                        (
                                                                                                                            pkgs.writeShellApplication
                                                                                                                                {
                                                                                                                                    name = "standard-output" ;
                                                                                                                                    runtimeInputs = [ pkgs.jq ] ;
                                                                                                                                    text =
                                                                                                                                        if input then
                                                                                                                                            ''
                                                                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported}"
                                                                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported}"
                                                                                                                                                : "${ "$" }{STATUS:?STATUS must be exported}"
                                                                                                                                                STANDARD_OUTPUT="$( jq '.' "$STANDARD_OUTPUT_FILE" )"
                                                                                                                                                jq \
                                                                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                                                                    --argjson STANDARD_OUTPUT "$STANDARD_OUTPUT" \
                                                                                                                                                    --argjson STATUS "$STATUS" \
                                                                                                                                                    '{
                                                                                                                                                        "standard-error" : $STANDARD_ERROR ,
                                                                                                                                                        "standard-output" : $STANDARD_OUTPUT ,
                                                                                                                                                        "status" : $STATUS
                                                                                                                                                    }'
                                                                                                                                            ''
                                                                                                                                        else
                                                                                                                                            ''
                                                                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported}"
                                                                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported}"
                                                                                                                                                : "${ "$" }{STATUS:?STATUS must be exported}"
                                                                                                                                                jq \
                                                                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                                                                    --rawfile STANDARD_OUTPUT "$STANDARD_OUTPUT_FILE" \
                                                                                                                                                    --argjson STATUS "$STATUS" \
                                                                                                                                                    '{
                                                                                                                                                        "standard-error" : $STANDARD_ERROR ,
                                                                                                                                                        "standard-output" : $STANDARD_OUTPUT ,
                                                                                                                                                        "status" : $STATUS
                                                                                                                                                    }'
                                                                                                                                            '' ;
                                                                                                                                }
                                                                                                                        )
                                                                                                                    ] ;
                                                                                                                text =
                                                                                                                    ''
                                                                                                                        SEQUENTIAL="$1"
                                                                                                                        GUEST_DIRECTORY="/tmp/8593654114813342/$SEQUENTIAL"
                                                                                                                        trap 'rm --recursive --force "$GUEST_DIRECTORY"' EXIT
                                                                                                                        mkdir --parents "$GUEST_DIRECTORY"
                                                                                                                        INPUT="$GUEST_DIRECTORY/input.json"
                                                                                                                        jq '.' > "$INPUT"
                                                                                                                        STANDARD_ERROR_FILE="$GUEST_DIRECTORY/standard-error"
                                                                                                                        export STANDARD_ERROR_FILE
                                                                                                                        STANDARD_OUTPUT_FILE="$GUEST_DIRECTORY/standard-output"
                                                                                                                        export STANDARD_OUTPUT_FILE
                                                                                                                        mapfile -d ''' -t ARGUMENTS < <( jq --raw-output0 '.arguments[]' "$INPUT" )
                                                                                                                        if jq --exit-status 'has("standard-input")' "$INPUT" > "$GUEST_DIRECTORY/test.standard-output" 2> "$GUEST_DIRECTORY/test.standard-error"
                                                                                                                        then
                                                                                                                            if jq --raw-output '.["standard-input"]' "$INPUT" | application "${ "$" }{ARGUMENTS[@]}" > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
                                                                                                                            then
                                                                                                                                STATUS="$?"
                                                                                                                            else
                                                                                                                                STATUS="$?"
                                                                                                                            fi
                                                                                                                        else
                                                                                                                            if application "${ "$" }{ARGUMENTS[@]}" > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
                                                                                                                            then
                                                                                                                                STATUS="$?"
                                                                                                                            else
                                                                                                                                STATUS="$?"
                                                                                                                            fi
                                                                                                                        fi
                                                                                                                        export STATUS
                                                                                                                        TIMESTAMP="$( date +%s )"
                                                                                                                        export TIMESTAMP
                                                                                                                        jq '.' "$INPUT" | standard-output
                                                                                                                    '' ;
                                                                                                            }
                                                                                                    )
                                                                                                ] ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                    text =
                                                                        ''
                                                                            TIMESTAMP="$( date +%s )"
                                                                            SEQUENTIAL="$( sequential )"
                                                                            HOST_DIRECTORY="/tmp/2273272985272428/$SEQUENTIAL"
                                                                            export HOST_DIRECTORY
                                                                            mkdir --parents "$HOST_DIRECTORY"
                                                                            touch "$HOST_DIRECTORY/pipes"
                                                                            mkdir --parents "$HOST_DIRECTORY/cleanup"
                                                                            trap 'nohup cleanup > "$HOST_DIRECTORY/cleanup/standard-output" 2> "$HOST_DIRECTORY/cleanup/standard-error" &' EXIT
                                                                            mkdir --parents "$HOST_DIRECTORY"
                                                                            make-mounts
                                                                            run-pipes
                                                                            STANDARD_ERROR_FILE="$HOST_DIRECTORY/standard-error"
                                                                            STANDARD_OUTPUT_FILE="$HOST_DIRECTORY/standard-output"
                                                                            export STANDARD_OUTPUT_FILE
                                                                            ${ builtins.concatStringsSep "\n" ( builtins.map ( export : ''export ${ export }="${ "$" }${ export }"'' ) exports ) }
                                                                            # shellcheck disable=SC2016
                                                                            EXPORTS_JSON='${ builtins.toJSON ( builtins.listToAttrs ( builtins.map ( export : { name = export ; value = ''${ "$" }${ export }'' ; } ) exports ) ) }'
                                                                            if [[ -t 0 ]]
                                                                            then
                                                                                if jq \
                                                                                    --null-input \
                                                                                    --sort-keys \
                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
                                                                                    --argjson TIMESTAMP "$TIMESTAMP" \
                                                                                    --args \
                                                                                    '{
                                                                                        "arguments" : $ARGS.positional ,
                                                                                        "exports" : $EXPORTS ,
                                                                                        "timestamp" : $TIMESTAMP
                                                                                    }' "$@" | user-environment "$SEQUENTIAL" > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
                                                                                then
                                                                                    STATUS="$?"
                                                                                else
                                                                                    STATUS="$?"
                                                                                fi
                                                                            else
                                                                                STANDARD_INPUT="$( cat )"
                                                                                if jq \
                                                                                    --null-input \
                                                                                    --sort-keys \
                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
                                                                                    --argjson SEQUENTIAL "$SEQUENTIAL" \
                                                                                    --arg STANDARD_INPUT "$STANDARD_INPUT" \
                                                                                    --argjson TIMESTAMP "$TIMESTAMP" \
                                                                                    --args \
                                                                                    '{
                                                                                        "arguments" : $ARGS.positional ,
                                                                                        "exports" : $EXPORTS ,
                                                                                        "sequential" : $SEQUENTIAL ,
                                                                                        "standard-input" : $STANDARD_INPUT ,
                                                                                        "timestamp" : $TIMESTAMP
                                                                                    }' "$@" | user-environment "$SEQUENTIAL" > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
                                                                                then
                                                                                    STATUS="$?"
                                                                                else
                                                                                    STATUS="$?"
                                                                                fi
                                                                            fi
                                                                            if [[ -s "$STANDARD_ERROR_FILE" ]]
                                                                            then
                                                                                echo it emitted to standard-error >&2
                                                                                exit 9
                                                                            fi
                                                                            if [[ "$STATUS" != 0 ]]
                                                                            then
                                                                                echo non-zero status >&2
                                                                                exit 9
                                                                            fi
                                                                            jq --raw-output --join-output '.["standard-error"]' "$STANDARD_ERROR_FILE" >&2
                                                                            jq --raw-output --join-output '.["standard-output"]' "$STANDARD_OUTPUT_FILE"
                                                                            EXIT_CODE="$( jq --raw-output ".status" "$STANDARD_OUTPUT_FILE" )"
                                                                            exit "$EXIT_CODE"
                                                                        '' ;
                                                                } ;
                                                    key = "4472958743678946" ;
                                                    imports = [ ( sequential.lib { input = input ; output = output ; } ).implementation ] ;
                                                    options.write-lazy-shell-application = lib.mkOption { type = lib.types.functionTo lib.types.package ; } ;
                                                } ;
                            in
                                {
                                    check = check ;
                                    checks =
                                        system : runNixOSTest :
                                            {
                                                easy =
                                                    check
                                                        system
                                                        runNixOSTest
                                                        {
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                            text =
                                                                ''
                                                                    # I could do stuff here but it is not needed / useful for many tests including this one
                                                                '' ;
                                                        }
                                                        {
                                                            channels = [ "fuzz" ] ;
                                                            exports = [ "ALPHA" ] ;
                                                            input = false ;
                                                            meta = { ... } : { } ;
                                                            mounts = { target = { source = "/build/mounts/directory" ; type = "read-write-bind-directory" ; } ; } ;
                                                            name = "foobar" ;
                                                            output = true ;
                                                            passthru = { ... } : { } ;
                                                            posts =
                                                                [
                                                                    {
                                                                        runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                                        text =
                                                                            ''
                                                                                while [[ ! -d /build/check/posts ]]
                                                                                do
                                                                                    sleep 1s
                                                                                done
                                                                                echo -n 187 >> "/build/mounts/directory/file"
                                                                            '' ;
                                                                    }
                                                                ] ;
                                                            runtime-environment = { pkgs , ... } : { FOO = "bar" ; } ;
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                            text =
                                                                ''
                                                                    # shellcheck disable=SC2129
                                                                    echo -n "$ALPHA" >> /mounts/target/file
                                                                    echo -n "$1" >> /mounts/target/file
                                                                '' ;
                                                        }
                                                        {
                                                            arguments = [ "118" ] ;
                                                            exports = { ALPHA = "152" ; } ;
                                                            standard-input = null ;
                                                        }
                                                        {
                                                            implementation = implementation ;
                                                            status = 0 ;
                                                        }
                                                        {
                                                            expected = { } ;
                                                            normalization = { } ;
                                                        }
                                                        {
                                                            expected = { } ;
                                                            normalization = { } ;
                                                        }
                                                        {
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                            text =
                                                                ''
                                                                    VERIFICATION="$( cat < /build/mounts/directory/file )"
                                                                    if [[ "$VERIFICATION" != "152118" ]]
                                                                    then
                                                                        echo "wrong verification $VERIFICATION" >&2
                                                                        exit 9
                                                                    fi
                                                                '' ;
                                                        }
                                                        {
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils pkgs.findutils ] ;
                                                            text =
                                                                ''
                                                                    CHECK_DIRECTORY=/build/check
                                                                    VERIFICATION="$( cat < /build/mounts/directory/file )"
                                                                    if [[ "$VERIFICATION" != "152118187" ]]
                                                                    then
                                                                        echo "wrong post verification $VERIFICATION" >&2
                                                                        find "$CHECK_DIRECTORY/posts" -type f -print -exec cat {} \;
                                                                        exit 9
                                                                    fi
                                                                '' ;
                                                        } ;
                                            } ;
                                    implementation = output implementation ;
                                } ;
            } ;
}