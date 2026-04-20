Class {
	#name : 'GrugProject',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GrugProject >> directory [
	^ directory
]

{ #category : 'accessing' }
GrugProject >> directory: anObject [
	directory := anObject
]

{ #category : 'as yet unclassified' }
GrugProject >> ripgrep [
	^ GrugRipgrep new
		workingDirectory: directory
]
