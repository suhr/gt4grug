Class {
	#name : 'GrugRipgrep',
	#superclass : 'Object',
	#instVars : [
		'workingDirectory',
		'patterns'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'as yet unclassified' }
GrugRipgrep >> initialize [
	patterns := OrderedCollection new
]

{ #category : 'as yet unclassified' }
GrugRipgrep >> pattern: aPattern [
	patterns add: aPattern
]

{ #category : 'as yet unclassified' }
GrugRipgrep >> run [
	| args out |
	args := OrderedCollection new.
	args add: '--json'.
	patterns do: [:p | args add: '-e'; add: p].
	out := GtExternalProcessBuilder new
		command: 'rg';
		args: args;
		workingDirectory: workingDirectory;
		output.
	^ ((Character lf) split:  out stdout trim) collect: [:s | STONJSON fromString: s]
]

{ #category : 'accessing' }
GrugRipgrep >> workingDirectory: anObject [
	workingDirectory := anObject
]
