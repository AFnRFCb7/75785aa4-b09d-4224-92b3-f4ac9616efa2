{
    inputs = { sequential.url = "github:AFnRFCb7/404a4e0b-3126-4dcc-a59b-5590bc5917f6" ; } ;
    outputs =
        { self , sequential } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixOSTest : { runtime-inputs , text } @setup : { channels , exports , mounts , input , name , output , posts , runtime-inputs , text } @application : { arguments , exports , standard-input } @runtime : { implementation , status } : { expected , normalization , runtime-inputs , text } @verification : { runtime-inputs , text } @post-verification :
                                    let
                                        check-directory = "/build/check" ;
                                        expected-directory = "${ check-directory }/expected" ;
                                        observed-directory = "${ check-directory }/observed" ;
                                        post-directory = index : "${ posts-directory }/${ builtins.toString index }" ;
                                        posts-directory = "${ check-directory }/posts" ;
                                        in
                                            runNixOSTest
                                                {
                                                    name = "check" ;
                                                    nodes.client =
                                                        { config , lib , pkgs , ... } @module :
                                                            {
                                                                config =
                                                                    {
                                                                        application =
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "application" ;
                                                                                    runtimeInputs =
                                                                                        [
                                                                                            (
                                                                                                let
                                                                                                    posts_ =
                                                                                                        let
                                                                                                            generator =
                                                                                                                index :
                                                                                                                    let
                                                                                                                        value = builtins.elemAt posts index ;
                                                                                                                        in
                                                                                                                            {
                                                                                                                                runtime-inputs =
                                                                                                                                    { pkgs , ... } :
                                                                                                                                        [
                                                                                                                                            pkgs.coreutils
                                                                                                                                            ( pkgs.writeShellApplication { name = "post" ; runtimeInputs = value.runtime-inputs module ; text =value.text ; } )
                                                                                                                                        ] ;
                                                                                                                                text =
                                                                                                                                    ''
                                                                                                                                        while [[ ! -d ${ posts-directory } ]]
                                                                                                                                        do
                                                                                                                                            sleep 1
                                                                                                                                        done
                                                                                                                                        mkdir --parents ${ post-directory index }
                                                                                                                                        trap 'touch "${ post-directory index }/FLAG"' EXIT
                                                                                                                                        if post > ${ post-directory index }/standard-output 2> ${ post-directory index }/standard-error
                                                                                                                                        then
                                                                                                                                            echo -n "$?" > ${ post-directory index }/status
                                                                                                                                        else
                                                                                                                                            echo -n "$?" > ${ post-directory index }/status
                                                                                                                                        fi
                                                                                                                                    '' ;
                                                                                                                            } ;
                                                                                                            in builtins.genList generator ( builtins.length posts ) ;
                                                                                                    in config.write-lazy-shell-application ( application // { posts = posts_ ; } )
                                                                                                )
                                                                                        ] ;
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
                                                                                                    COUNT=0
                                                                                                    while [[ "$COUNT" -lt ${ builtins.toString ( builtins.length posts ) } ]]
                                                                                                    do
                                                                                                        COUNT="$( find ${ posts-directory } -maxdepth 2 -mindepth 2 -type f -name "FLAG" | wc --lines )"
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
                                                                                                    (
                                                                                                        if output then
                                                                                                            pkgs.writeShellApplication
                                                                                                                {
                                                                                                                    name = "standard-output" ;
                                                                                                                    runtimeInputs = [ pkgs.jq ] ;
                                                                                                                    text =
                                                                                                                        ''
                                                                                                                            jq --sort-keys '.' ${ builtins.toFile "standard-output.json" ( builtins.toJSON standard-output ) }
                                                                                                                        '' ;
                                                                                                                }
                                                                                                        else
                                                                                                            pkgs.writeShellApplication
                                                                                                                {
                                                                                                                    name = "standard-output" ;
                                                                                                                    runtimeInputs = [ pkgs.coreutils ] ;
                                                                                                                    text =
                                                                                                                        ''
                                                                                                                            cat ${ builtins.toFile "standard-output" standard-output }
                                                                                                                        '' ;
                                                                                                                }
                                                                                                    )
                                                                                                ] ;
                                                                                            text =
                                                                                                ''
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
                                                                                                    diff --recursive --unified ${ expected-directory } ${ observed-directory }
                                                                                                    ###
                                                                                                    SEQUENTIAL=0000000000000001
                                                                                                    HOST_DIRECTORY=/tmp/2273272985272428/$SEQUENTIAL/
                                                                                                    # HOST_DIRECTORY=/tmp/2273272985272428/$SEQUENTIAL/channels/${ name }/mount
                                                                                                    ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ ! -f "$HOST_DIRECTORY/channels/${ name }/mount" ]] ; then echo no ${ name } expected directory ; exit 9 ;'' ) expected ) ) }
                                                                                                    ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ ! -f "$HOST_DIRECTORY/channels/${ name }/mount" ]] ; then echo no ${ name } normalization directory ; exit 9 ;'' ) normalization ) ) }
                                                                                                    find "$HOST_DIRECTORY/channels" -mindepth 2 -maxdepth 2 -type f -name mount | sort | while read -r FILE
                                                                                                    do
                                                                                                        DIR="$( dirname "$FILE" )"
                                                                                                        BASE="$( basename "$DIR" )"
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ "$BASE" == "${ name }" ]] ; then mkdir --parents "${ expected-directory }/channels" ; cat ${ builtins.toFile "expected" value } > "${ expected-directory }/channels/mount" ; fi'' ) expected ) ) }
                                                                                                        if [[ ! -f "${ expected-directory }/channels/${ name }/mount" ]]
                                                                                                        then
                                                                                                            mkdir --parents "${ expected-directory }/channels/${ name }"
                                                                                                            touch "$EXPECTED/channels/${ name }/mount"
                                                                                                        fi
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value : ''if [[ "$BASE" == "${ name }" ]] ; then mkdir --parents "${ observed-directory }/channels" ; ${ value } "$FILE" > "${ observed-directory }/channels/mount" ; fi'' ) normalization ) ) }
                                                                                                        if [[ ! -f "${ observed-directory }/channels/${ name }/mount" ]]
                                                                                                        then
                                                                                                            mkdir --parents "${ observed-directory }/channels/${ name }"
                                                                                                            cat "$FILE" > "${ observed-directory }/channels/${ name }/mount"
                                                                                                        fi
                                                                                                    done
                                                                                                    if ! diff --recursive --unified "${ expected-directory }" "${ observed-directory }"
                                                                                                    then
                                                                                                        find "$HOST_DIRECTORY/channels" -type f | while read -r FILE
                                                                                                        do
                                                                                                            echo
                                                                                                            echo "$FILE" >&2
                                                                                                            od --address-radix=none --format=x1c "$FILE"
                                                                                                        done
                                                                                                        exit 9
                                                                                                    fi
                                                                                                    ###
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
                                                    testScript =
                                                        ''
                                                            client.wait_for_unit("multi-user.target")
                                                            client.succeed("setup")
                                                            client.succeed("application")
                                                            client.succeed("verification")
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
                                                        { channels , exports , mounts , input , name , output , posts , runtime-inputs , text } :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    name = name ;
                                                                    runtimeInputs =
                                                                        [
                                                                            pkgs.coreutils
                                                                            pkgs.jq
                                                                            config.sequential.packages.use
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "cleanup" ;
                                                                                        runtimeInputs =
                                                                                            [
                                                                                                pkgs.coreutils
                                                                                                pkgs.util-linux
                                                                                                (
                                                                                                    pkgs.writeShellApplication
                                                                                                        {
                                                                                                            name = "post" ;
                                                                                                            runtimeInputs = [ pkgs.coreutils pkgs.util-linux ] ;
                                                                                                            text =
                                                                                                                ''
                                                                                                                    : "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"
                                                                                                                    exec 169> "$HOST_DIRECTORY/cleanup.lock"
                                                                                                                    flock -s 169
                                                                                                                    POST="$1"
                                                                                                                    exec "$POST"
                                                                                                                '' ;
                                                                                                        }
                                                                                                )
                                                                                            ] ;
                                                                                        text =
                                                                                            let
                                                                                                mapper =
                                                                                                    { runtime-inputs , text } :
                                                                                                        ''
                                                                                                            nohup  ${ pkgs.writeShellApplication { name = "post" ; runtimeInputs = runtime-inputs module ; text = text ; } }/bin/post > "$HOST_DIRECTORY/post/standard-output/${ name }" 2> "$HOST_DIRECTORY/post/standard-error/${ name }" &
                                                                                                        '' ;
                                                                                                in
                                                                                                    ''
                                                                                                        : "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"
                                                                                                        mkdir --parents "$HOST_DIRECTORY/post/standard-error"
                                                                                                        mkdir --parents "$HOST_DIRECTORY/post/standard-output"
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.map mapper posts ) }
                                                                                                        mkdir --parents "$HOST_DIRECTORY/pid/standard-error"
                                                                                                        mkdir --parents "$HOST_DIRECTORY/pid/standard-output"
                                                                                                        exec 113> "$HOST_DIRECTORY/cleanup.lock"
                                                                                                        flock -x 113
                                                                                                        while IFS= read -r PID
                                                                                                        do
                                                                                                            kill "$PID" > "$HOST_DIRECTORY/pid/standard-output/$PID" 2> "$HOST_DIRECTORY/pid/standard-error/$PID" || true
                                                                                                        done < "$HOST_DIRECTORY/pipes"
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
                                                                                                                [
                                                                                                                    ''
                                                                                                                        mkdir --parents "$HOST_DIRECTORY/channels/${ name }"
                                                                                                                    ''
                                                                                                                    ''
                                                                                                                        touch "$HOST_DIRECTORY/channels/${ name }/mount"
                                                                                                                    ''
                                                                                                                ] ;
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
                                                                                                in builtins.concatStringsSep "\n" ( builtins.concatLists [ [ '': "${ "$" }{HOST_DIRECTORY?:HOST_DIRECTORY must be exported}"'' ''mkdir --parents "$HOST_DIRECTORY/mounts"'' ] ( builtins.concatLists ( builtins.attrValues ( builtins.mapAttrs mappers.mounts mounts ) ) ) ( builtins.concatLists ( builtins.map mappers.channels channels ) ) ] ) ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "run-pipes" ;
                                                                                        runtimeInputs = [ pkgs.coreutils ] ;
                                                                                        text =
                                                                                            let
                                                                                                mapper =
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
                                                                                                in builtins.concatStringsSep "\n" ( builtins.concatLists [ [ '': "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"'' ''mkdir --parents "$HOST_DIRECTORY"'' ] ( builtins.concatLists ( builtins.attrValues ( builtins.mapAttrs mapper mounts ) ) ) ] ) ;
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
                                                                                                        channels = name : [ "--bind" "$HOST_DIRECTORY/channels/${ name }/mount" "/channels/${ name }" ] ;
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
                                                                                                                                                : "${ "$" }{TIMESTAMP:?TIMESTAMP must be exported}"
                                                                                                                                                STANDARD_OUTPUT="$( jq '.' "$STANDARD_OUTPUT_FILE" )"
                                                                                                                                                jq \
                                                                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                                                                    --argjson STANDARD_OUTPUT "$STANDARD_OUTPUT" \
                                                                                                                                                    --argjson STATUS "$STATUS" \
                                                                                                                                                    --argjson TIMESTAMP "$TIMESTAMP" \
                                                                                                                                                    '{
                                                                                                                                                        "input" : . ,
                                                                                                                                                        "output" :
                                                                                                                                                            {
                                                                                                                                                                "standard-error" : $STANDARD_ERROR ,
                                                                                                                                                                "standard-output" : $STANDARD_OUTPUT ,
                                                                                                                                                                "status" : $STATUS ,
                                                                                                                                                                "timestamp" : $TIMESTAMP
                                                                                                                                                            }
                                                                                                                                                    }'
                                                                                                                                            ''
                                                                                                                                        else
                                                                                                                                            ''
                                                                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported}"
                                                                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported}"
                                                                                                                                                : "${ "$" }{STATUS:?STATUS must be exported}"
                                                                                                                                                : "${ "$" }{TIMESTAMP:?TIMESTAMP must be exported}"
                                                                                                                                                jq \
                                                                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                                                                    --rawfile STANDARD_OUTPUT "$STANDARD_OUTPUT_FILE" \
                                                                                                                                                    --argjson STATUS "$STATUS" \
                                                                                                                                                    --argjson TIMESTAMP "$TIMESTAMP" \
                                                                                                                                                    '{
                                                                                                                                                        "input" : . ,
                                                                                                                                                        "output" :
                                                                                                                                                            {
                                                                                                                                                                "standard-error" : $STANDARD_ERROR ,
                                                                                                                                                                "standard-output" : $STANDARD_OUTPUT ,
                                                                                                                                                                "status" : $STATUS ,
                                                                                                                                                                "timestamp" : $TIMESTAMP
                                                                                                                                                            }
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
                                                                            mkdir --parents "$HOST_DIRECTORY"
                                                                            touch "$HOST_DIRECTORY/pipes"
                                                                            trap cleanup EXIT
                                                                            export HOST_DIRECTORY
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
                                                                            standard-error
                                                                            standard-output
                                                                            status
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
                                                            exports = [ "ALPHA" ] ;
                                                            mounts = { target = { source = "/build/mounts/directory" ; type = "read-write-bind-directory" ; } ; } ;
                                                            input = false ;
                                                            name = "foobar" ;
                                                            output = true ;
                                                            posts =
                                                                [
                                                                    {
                                                                        runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                                        text =
                                                                            ''
                                                                                echo -n 187 >> "/build/mounts/directory/file"
                                                                            '' ;
                                                                    }
                                                                ] ;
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
                                                            standard-output =
                                                                {
                                                                    input = { arguments = [ "118" ] ; exports = { ALPHA = "$ALPHA" ; } ; } ;
                                                                    output = { standard-error = "" ; standard-output = "" ; status = 0 ; } ;
                                                                } ;
                                                            status = 0 ;
                                                        }
                                                        {
                                                            expected = { } ;
                                                            normalization = { } ;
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