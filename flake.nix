{
    inputs = { sequential.url = "github:AFnRFCb7/404a4e0b-3126-4dcc-a59b-5590bc5917f6" ; } ;
    outputs =
        { self , sequential } :
            {
                lib =
                    { input , output } :
                        let
                            check =
                                system : runNixOSTest : { runtime-inputs , text } @setup : { exports , mounts , input , name , output , post , runtime-inputs , text } @application : { arguments , standard-input } @runtime : { status , standard-output } : { runtime-inputs , text } @verification : { runtime-inputs , text } @post-verification :
                                    runNixOSTest
                                        {
                                            name = "check" ;
                                            nodes.client =
                                                { config , lib , pkgs , ... } @module :
                                                    {
                                                        config =
                                                            {
                                                                application =
                                                                    let
                                                                        post_ =
                                                                            let
                                                                                generator =
                                                                                    index :
                                                                                        let
                                                                                            application =
                                                                                                pkgs.writeShellApplication
                                                                                                    {
                                                                                                        name = "post" ;
                                                                                                        runtimeInputs = [ ] ;
                                                                                                        text =
                                                                                                            ''
                                                                                                                : "${ "$" }{POST:?POST must be exported}"
                                                                                                                mkdir --parents "$POST/${ builtins.toString index }
                                                                                                                if ${ value } > "$POST/${ builtins.toString index }/standard-output" 2> "$POST/${ builtins.toString index }/standard-error"
                                                                                                                then
                                                                                                                    echo "$?" > "$POST/${ builtins.toString index }/status"
                                                                                                                else
                                                                                                                    echo "$?" > "$POST/${ builtins.toString index }/status"
                                                                                                                fi
                                                                                                                touch "$POST/${ builtins.toString index }/FLAG
                                                                                                            '' ;
                                                                                                    } ;
                                                                                            value = builtins.elemAt posts index ;
                                                                                            in "${ application }/bin/post" ;
                                                                                in builtins.genList generator ( builtins.length post ) ;
                                                                        in config.lazy-shell-application ( application // { post = post_ ; } ) ;
                                                                environment.systemPackages =
                                                                    [
                                                                        (
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "check" ;
                                                                                    runtimeInputs =
                                                                                        [
                                                                                            config.application
                                                                                            config.setup
                                                                                            config.verification
                                                                                            pkgs.coreutils
                                                                                            pkgs.diffutils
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
                                                                                            CHECK_DIRECTORY=/build/check
                                                                                            export CHECK_DIRECTORY
                                                                                            export POST="$CHECK_DIRECTORY/post"
                                                                                            mkdir --parents "$POST"
                                                                                            mkdir --parents "$CHECK_DIRECTORY/expected/setup"
                                                                                            touch "$CHECK_DIRECTORY/expected/setup/standard-error"
                                                                                            touch "$CHECK_DIRECTORY/expected/setup/standard-output"
                                                                                            echo 0 > "$CHECK_DIRECTORY/expected/setup/status"
                                                                                            mkdir --parents "$CHECK_DIRECTORY/expected/application"
                                                                                            touch "$CHECK_DIRECTORY/expected/application/standard-error"
                                                                                            standard-output > "$CHECK_DIRECTORY/expected/application/standard-output"
                                                                                            echo ${ builtins.toString status } > "$CHECK_DIRECTORY/expected/application/status"
                                                                                            mkdir --parents "$CHECK_DIRECTORY/expected/verification"
                                                                                            touch "$CHECK_DIRECTORY/expected/verification/standard-error"
                                                                                            touch "$CHECK_DIRECTORY/expected/verification/standard-output"
                                                                                            echo 0 > "$CHECK_DIRECTORY/expected/verification/status"
                                                                                            mkdir --parents "$CHECK_DIRECTORY/observed/setup"
                                                                                            if setup > "$CHECK_DIRECTORY/observed/setup/standard-output" 2> "$CHECK_DIRECTORY/observed/setup/standard-error"
                                                                                            then
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/setup/status"
                                                                                            else
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/setup/status"
                                                                                            fi
                                                                                            mkdir --parents "$CHECK_DIRECTORY/observed/application"
                                                                                            if application ${ lib.escapeShellArgs runtime.arguments } ${ if builtins.typeOf runtime.standard-input == "null" then "" else "< ${ builtins.toFile "standard-input" ( builtins.toString runtime.standard-input ) }" } > "$CHECK_DIRECTORY/observed/application/standard-output" 2> "$CHECK_DIRECTORY/observed/application/standard-error"
                                                                                            then
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/application/status"
                                                                                            else
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/application/status"
                                                                                            fi
                                                                                            mkdir --parents "$CHECK_DIRECTORY/observed/verification"
                                                                                            if verification > "$CHECK_DIRECTORY/observed/verification/standard-output" 2> "$CHECK_DIRECTORY/observed/verification/standard-error"
                                                                                            then
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/verification/status"
                                                                                            else
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/verification/status"
                                                                                            fi
                                                                                            diff --recursive --unified "$CHECK_DIRECTORY/expected" "$CHECK_DIRECTORY/observed"
                                                                                        '' ;
                                                                                }
                                                                        )
                                                                        (
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "post-check" ;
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
                                                                                            CHECK_DIRECTORY=/build/check
                                                                                            trap 'rm --recursive --force "$CHECK_DIRECTORY"' EXIT
                                                                                            export POST="$CHECK_DIRECTORY/post"
                                                                                            mkdir --parents "$POST"
                                                                                            COUNT=0
                                                                                            while [[ "$COUNT" -lt ${ builtins.toString ( builtins.length post ) } ]]
                                                                                            do
                                                                                                COUNT="$( find "$POST" -maxdepth 2 -mindepth 2 -type f -name "FLAG" | wc --lines )"
                                                                                                sleep 1
                                                                                            done
                                                                                            export MOUNTS="$CHECK_DIRECTORY/mounts"
                                                                                            mkdir --parents "$CHECK_DIRECTORY/expected/post-verification"
                                                                                            touch "$CHECK_DIRECTORY/expected/post-verification/standard-error"
                                                                                            touch "$CHECK_DIRECTORY/expected/post-verification/standard-output"
                                                                                            echo 0 > "$CHECK_DIRECTORY/expected/post-verification/status"
                                                                                            mkdir --parents "$CHECK_DIRECTORY/observed/post-verification"
                                                                                            if post-verification > "$CHECK_DIRECTORY/observed/post-verification/standard-output" 2> "$CHECK_DIRECTORY/observed/post-verification/standard-error"
                                                                                            then
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/post-verification/status"
                                                                                            else
                                                                                                echo "$?" > "$CHECK_DIRECTORY/observed/post-verification/status"
                                                                                            fi
                                                                                            diff --recursive --unified "$CHECK_DIRECTORY/expected" "$CHECK_DIRECTORY/observed"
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
                                                    client.succeed("check")
                                                    client.succeed("post-check")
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
                                                        { exports , mounts , input , name , output , post , runtime-inputs , text } :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    name = name ;
                                                                    runtimeInputs =
                                                                        [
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
                                                                                                    name : value :
                                                                                                        ''
                                                                                                            nohup post ${ lib.escapeShellArg value } > "$HOST_DIRECTORY/post/standard-output/${ name }" 2> "$HOST_DIRECTORY/post/standard-error/${ name }" &
                                                                                                        '' ;
                                                                                                in
                                                                                                    ''
                                                                                                        : "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"
                                                                                                        mkdir --parents "$HOST_DIRECTORY/post/standard-error"
                                                                                                        mkdir --parents "$HOST_DIRECTORY/post/standard-output"
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mapper post ) ) }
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
                                                                                                mapper =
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
                                                                                                in builtins.concatStringsSep "\n" ( builtins.concatLists [ [ '': "${ "$" }{HOST_DIRECTORY?:HOST_DIRECTORY must be exported"'' ''mkdir --parents "$HOST_DIRECTORY/mounts"'' ] ] ( builtins.attrValues ( builtins.mapAttrs mapper mounts ) ) ) ;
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
                                                                                                                    nohup cat "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" > ${ lib.escapeShellArg source } &
                                                                                                                ''
                                                                                                                ''
                                                                                                                    PID="$!"
                                                                                                                ''
                                                                                                                ''
                                                                                                                    echo "$PID" >> "$HOST_DIRECTORY/pipes"
                                                                                                                ''
                                                                                                            ]
                                                                                                        else [ ] ;
                                                                                                in builtins.concatStringsSep "\n" ( builtins.concatLists [ [ '': "${ "$" }{HOST_DIRECTORY:?HOST_DIRECTORY must be exported}"'' ''mkdir --parents "$HOST_DIRECTORY"'' ] ( builtins.attrValues ( builtins.mapAttrs mapper mounts ) ) ] ) ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "standard-error" ;
                                                                                        runtimeInputs = [ pkgs.jq ] ;
                                                                                        text =
                                                                                            if output then ""
                                                                                            else
                                                                                                ''
                                                                                                    : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported"}
                                                                                                    jq --raw-output '.output["standard-error"]' "$STANDARD_OUTPUT_FILE"
                                                                                                '' ;
                                                                                        }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "standard-output" ;
                                                                                        runtimeInputs = [ pkgs.jq ] ;
                                                                                        text =
                                                                                            if output then
                                                                                                ''
                                                                                                    : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported"}
                                                                                                    jq '.' "$STANDARD_OUTPUT_FILE"
                                                                                                ''
                                                                                            else
                                                                                                ''
                                                                                                    : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported"}
                                                                                                    jq --raw-output '.output["standard-output"]' "$STANDARD_OUTPUT_FILE"
                                                                                                '' ;
                                                                                        }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "status" ;
                                                                                        runtimeInputs = [ pkgs.jq ] ;
                                                                                        text =
                                                                                            ''
                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported"}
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
                                                                                                mapper =
                                                                                                    name : { source , type } :
                                                                                                        if type == "memory" then [ "--tmpfs" "/mounts/${ name }" ]
                                                                                                        else if type == "pipe" then [ "--bind" "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" "/mounts/${ name }" ]
                                                                                                        else if type == "temporary-directory" then [ "--bind" "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" "/mounts/${ name }" ]
                                                                                                        else if type == "temporary-file" then [ "--bind" "$HOST_DIRECTORY/mounts/${ type }/${ name }/mount" "/mounts/${ name }" ]
                                                                                                        else if type == "read-only-bind-directory" || type == "read-only-bind-file" then [ "--ro-bind" source "/mounts/${ name }" ]
                                                                                                        else if type == "read-write-bind-directory" || type == "read-write-bind-file" then [ "--bind" source "/mounts/${ name }" ]
                                                                                                        else builtins.throw ( builtins.toJSON { code = 7933966189297445 ; name = name ; source = source ; type = type ; } ) ;
                                                                                                in builtins.attrValues ( builtins.mapAttrs mapper mounts ) ;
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
                                                                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported"}
                                                                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported"}
                                                                                                                                                : "${ "$" }{STATUS:?STATUS must be exported"}
                                                                                                                                                : "${ "$" }{TIMESTAMP:?TIMESTAMP must be exported"}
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
                                                                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported"}
                                                                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported"}
                                                                                                                                                : "${ "$" }{STATUS:?STATUS must be exported"}
                                                                                                                                                : "${ "$" }{TIMESTAMP:?TIMESTAMP must be exported"}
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
                                                                                                                        declare -A EXPORTS
                                                                                                                        while IFS= read -r -d ''' NAME && IFS= read -r -d ''' VALUE
                                                                                                                        do
                                                                                                                            export "$NAME=$VALUE"
                                                                                                                        done < <( jq --raw-output0 '.exports | to_entries[] | .key, .value' "$INPUT" )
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
                                                                            EXPORTS_JSON="$( jq --null-input --sort-keys --args '$ARGS.positional | map(capture("^(?<name>[^=]+)=(?<value>.*)$") | { (.name) : .value } ) | add // {}' "${ "$" }{exports[@]}" )"
                                                                            if [[ -t 0 ]]
                                                                            then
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
                                                                            else
                                                                                if jq \
                                                                                    --null-input \
                                                                                    --sort-keys \
                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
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
                                                    imports = [ ( sequential.lib { } ).implementation ] ;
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
                                                            exports = { ALPHA = "152" ; } ;
                                                            mounts = { target = { source = "/build/mounts/directory" ; type = "read-write-bind-directory" ; } ; } ;
                                                            input = false ;
                                                            name = "foobar" ;
                                                            output = true ;
                                                            post =
                                                                [
                                                                    (
                                                                        pkgs.writeShellApplication
                                                                            {
                                                                                name = "post" ;
                                                                                runtimeInputs = [ pkgs.coreutils ] ;
                                                                                text =
                                                                                    ''
                                                                                        echo -n 187 >> "/build/mounts/directory/file"
                                                                                    '' ;
                                                                            }
                                                                    )
                                                                ] ;
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                            text =
                                                                ''
                                                                    echo -n "$ALPHA" >> /mounts/target/file
                                                                    echo -n "$1" >> /mounts/target/file
                                                                    cat >> /mounts/target/file
                                                                '' ;
                                                        }
                                                        {
                                                            arguments = [ "118" ] ;
                                                            standard-input = "130" ;
                                                        }
                                                        {
                                                            standard-output = "" ;
                                                            status = 0 ;
                                                        }
                                                        {
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                            text =
                                                                ''
                                                                    VERIFICATION="$( cat < /build/mounts/directory/file )"
                                                                    if [[ "$VERIFICATION" != "152118130" ]
                                                                    then
                                                                        echo "wrong verification" >&2
                                                                        exit 9
                                                                    fi
                                                                '' ;
                                                        }
                                                        {
                                                            runtime-inputs = { pkgs , ... } : [ pkgs.coreutils ] ;
                                                            text =
                                                                ''
                                                                    VERIFICATION="$( cat < /build/mounts/directory/file )"
                                                                    if [[ "$VERIFICATION" != "152118130187" ]
                                                                    then
                                                                        echo "wrong verification" >&2
                                                                        exit 9
                                                                    fi
                                                                '' ;
                                                        } ;
                                            } ;
                                    implementation = output implementation ;
                                } ;
            } ;
}